# main.tf - основная конфигурация инфраструктуры

terraform {
  required_version = ">= 1.0"
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.89"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.11"
    }
  }

  backend "s3" {
    endpoint   = "storage.yandexcloud.net"
    bucket     = "tf-state-bucket"
    region     = "ru-central1"
    key        = "future-2.0/terraform.tfstate"
    access_key = var.yc_access_key
    secret_key = var.yc_secret_key

    skip_region_validation      = true
    skip_credentials_validation = true
  }
}

provider "yandex" {
  zone      = var.yc_zone
  folder_id = var.yc_folder_id
  token     = var.yc_token
}

provider "kubernetes" {
  host                   = module.kubernetes.cluster_external_v4_endpoint
  cluster_ca_certificate = module.kubernetes.cluster_ca_certificate
  token                  = var.yc_token
}

provider "helm" {
  kubernetes {
    host                   = module.kubernetes.cluster_external_v4_endpoint
    cluster_ca_certificate = module.kubernetes.cluster_ca_certificate
    token                  = var.yc_token
  }
}

# Локальные значения для повторного использования
locals {
  common_tags = {
    Project     = "future-2-0"
    Environment = var.environment
    Owner       = "data-engineering-team"
    ManagedBy   = "terraform"
  }

  # CIDR блоки для разных окружений
  cidr_blocks = {
    dev = {
      vpc_cidr     = "10.1.0.0/16"
      public_subnet  = "10.1.1.0/24"
      private_subnet = "10.1.2.0/24"
      data_subnet    = "10.1.3.0/24"
    }
    staging = {
      vpc_cidr     = "10.2.0.0/16"
      public_subnet  = "10.2.1.0/24"
      private_subnet = "10.2.2.0/24"
      data_subnet    = "10.2.3.0/24"
    }
    prod = {
      vpc_cidr     = "10.3.0.0/16"
      public_subnet  = "10.3.1.0/24"
      private_subnet = "10.3.2.0/24"
      data_subnet    = "10.3.3.0/24"
    }
  }

  current_cidr = local.cidr_blocks[var.environment]
}

# Модуль сети
module "network" {
  source = "./modules/network"

  environment    = var.environment
  vpc_cidr       = local.current_cidr.vpc_cidr
  public_subnet  = local.current_cidr.public_subnet
  private_subnet = local.current_cidr.private_subnet
  data_subnet    = local.current_cidr.data_subnet
  zones          = var.zones

  tags = local.common_tags
}

# Модуль хранилища
module "storage" {
  source = "./modules/storage"

  environment = var.environment
  project_id  = var.yc_folder_id

  tags = local.common_tags
}

# Модуль баз данных
module "database" {
  source = "./modules/database"

  environment      = var.environment
  subnet_id        = module.network.data_subnet_id
  security_group_id = module.network.database_security_group_id
  db_username      = var.db_username
  db_password      = var.db_password

  # Размеры инстансов в зависимости от окружения
  dwh_size = var.environment == "prod" ? "s2.2xlarge" : "s2.large"
  fintech_db_size = var.environment == "prod" ? "s2.large" : "s2.small"

  tags = local.common_tags

  depends_on = [module.network]
}

# Модуль Kubernetes
module "kubernetes" {
  source = "./modules/kubernetes"

  environment          = var.environment
  subnet_id            = module.network.private_subnet_id
  k8s_version          = var.k8s_version
  node_count           = var.k8s_node_count
  node_disk_size       = var.k8s_node_disk_size
  node_cores           = var.k8s_node_cores
  node_memory          = var.k8s_node_memory
  service_account_name = var.k8s_service_account_name

  tags = local.common_tags

  depends_on = [module.network, module.database]
}

# Message Queue (Kafka)
resource "yandex_message_queue" "data_events" {
  name = "data-events-${var.environment}"
  visibility_timeout_seconds = 30
  message_retention_seconds  = 345600 # 4 days
  receive_wait_time_seconds  = 10

  tags = local.common_tags
}

# Bastion Host для безопасного доступа
resource "yandex_compute_instance" "bastion" {
  name        = "bastion-${var.environment}"
  platform_id = "standard-v3"
  zone        = var.zones[0]

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = "fd827b91d99psvq5fjit" # Ubuntu 22.04
      size     = 20
    }
  }

  network_interface {
    subnet_id = module.network.public_subnet_id
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
    user-data = file("${path.module}/scripts/user-data/bastion-setup.sh")
  }

  scheduling_policy {
    preemptible = var.environment != "prod"
  }

  tags = local.common_tags
}

# Load Balancer для портала самообслуживания
resource "yandex_lb_network_load_balancer" "portal_lb" {
  name = "portal-lb-${var.environment}"

  listener {
    name = "portal-http"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  listener {
    name = "portal-https"
    port = 443
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.portal_targets.id

    healthcheck {
      name = "http"
      http_options {
        port = 8080
        path = "/health"
      }
    }
  }

  tags = local.common_tags
}

resource "yandex_lb_target_group" "portal_targets" {
  name = "portal-targets-${var.environment}"

  dynamic "target" {
    for_each = module.kubernetes.k8s_node_ips
    content {
      subnet_id = module.network.private_subnet_id
      address   = target.value
    }
  }

  tags = local.common_tags
}
