# outputs.tf - вывод ключевых параметров инфраструктуры

# Network outputs
output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.network.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.network.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = module.network.private_subnet_id
}

output "data_subnet_id" {
  description = "ID of the data subnet"
  value       = module.network.data_subnet_id
}

# Database outputs
output "dwh_host" {
  description = "DWH PostgreSQL hostname"
  value       = module.database.dwh_host
  sensitive   = true
}

output "fintech_db_host" {
  description = "FinTech MySQL hostname"
  value       = module.database.fintech_db_host
  sensitive   = true
}

output "ydb_endpoint" {
  description = "YDB endpoint for analytics"
  value       = module.database.ydb_endpoint
}

# Kubernetes outputs
output "k8s_cluster_id" {
  description = "Kubernetes cluster ID"
  value       = module.kubernetes.cluster_id
}

output "k8s_cluster_external_endpoint" {
  description = "Kubernetes cluster external endpoint"
  value       = module.kubernetes.cluster_external_v4_endpoint
}

output "k8s_cluster_ca_certificate" {
  description = "Kubernetes cluster CA certificate"
  value       = module.kubernetes.cluster_ca_certificate
  sensitive   = true
}

# Storage outputs
output "data_lake_bucket" {
  description = "Data Lake bucket name"
  value       = module.storage.data_lake_bucket
}

output "backup_bucket" {
  description = "Backup bucket name"
  value       = module.storage.backup_bucket
}

# Bastion outputs
output "bastion_public_ip" {
  description = "Bastion host public IP address"
  value       = yandex_compute_instance.bastion.network_interface.0.nat_ip_address
}

output "bastion_ssh_command" {
  description = "SSH command to connect to bastion host"
  value       = "ssh -i ~/.ssh/id_rsa ubuntu@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}"
}

# Message Queue outputs
output "message_queue_url" {
  description = "Message Queue URL"
  value       = yandex_message_queue.data_events.id
}

# Load Balancer outputs
output "load_balancer_ip" {
  description = "Load Balancer external IP address"
  value       = yandex_lb_network_load_balancer.portal_lb.listener[*].external_address_spec[*].address
}

# Security outputs
output "security_group_ids" {
  description = "Map of security group IDs"
  value       = module.network.security_group_ids
}

# Connection strings (sensitive)
output "database_connection_strings" {
  description = "Database connection strings"
  value       = {
    dwh      = "postgresql://${var.db_username}:${var.db_password}@${module.database.dwh_host}:5432/dwh"
    fintech  = "mysql://${var.db_username}:${var.db_password}@${module.database.fintech_db_host}:3306/fintech"
    ydb      = module.database.ydb_endpoint
  }
  sensitive = true
}

# Infrastructure summary
output "infrastructure_summary" {
  description = "Summary of deployed infrastructure"
  value = {
    environment          = var.environment
    vpc_cidr            = local.current_cidr.vpc_cidr
    kubernetes_nodes    = var.k8s_node_count
    databases = {
      dwh      = module.database.dwh_host != "" ? "Deployed" : "Not deployed"
      fintech  = module.database.fintech_db_host != "" ? "Deployed" : "Not deployed"
      ydb      = module.database.ydb_endpoint != "" ? "Deployed" : "Not deployed"
    }
    storage = {
      data_lake = module.storage.data_lake_bucket != "" ? "Deployed" : "Not deployed"
      backup    = module.storage.backup_bucket != "" ? "Deployed" : "Not deployed"
    }
    networking = {
      bastion_ip    = yandex_compute_instance.bastion.network_interface.0.nat_ip_address
      load_balancer = yandex_lb_network_load_balancer.portal_lb.listener[*].external_address_spec[*].address
    }
  }
}
