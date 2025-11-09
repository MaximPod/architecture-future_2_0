# variables.tf - определение всех переменных

# Yandex Cloud credentials
variable "yc_token" {
  type        = string
  description = "Yandex Cloud OAuth token"
  sensitive   = true
}

variable "yc_folder_id" {
  type        = string
  description = "Yandex Cloud folder ID"
}

variable "yc_cloud_id" {
  type        = string
  description = "Yandex Cloud ID"
}

variable "yc_access_key" {
  type        = string
  description = "Yandex Cloud storage access key for terraform backend"
  sensitive   = true
}

variable "yc_secret_key" {
  type        = string
  description = "Yandex Cloud storage secret key for terraform backend"
  sensitive   = true
}

variable "yc_zone" {
  type        = string
  description = "Yandex Cloud default zone"
  default     = "ru-central1-a"
}

# Environment configuration
variable "environment" {
  type        = string
  description = "Environment (dev, staging, prod)"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "zones" {
  type        = list(string)
  description = "List of availability zones"
  default     = ["ru-central1-a", "ru-central1-b", "ru-central1-c"]
}

# Network configuration
variable "enable_nat" {
  type        = bool
  description = "Enable NAT gateway for private subnets"
  default     = true
}

# Database configuration
variable "db_username" {
  type        = string
  description = "Database administrator username"
  default     = "admin"
}

variable "db_password" {
  type        = string
  description = "Database administrator password"
  sensitive   = true
}

variable "dwh_storage_size" {
  type        = number
  description = "DWH storage size in GB"
  default     = 100
}

# Kubernetes configuration
variable "k8s_version" {
  type        = string
  description = "Kubernetes version"
  default     = "1.28"
}

variable "k8s_node_count" {
  type        = number
  description = "Number of Kubernetes nodes"
  default     = 3
}

variable "k8s_node_disk_size" {
  type        = number
  description = "Kubernetes node disk size in GB"
  default     = 64
}

variable "k8s_node_cores" {
  type        = number
  description = "Kubernetes node CPU cores"
  default     = 4
}

variable "k8s_node_memory" {
  type        = number
  description = "Kubernetes node memory in GB"
  default     = 8
}

variable "k8s_service_account_name" {
  type        = string
  description = "Kubernetes service account name"
  default     = "k8s-service-account"
}

# Security configuration
variable "ssh_public_key_path" {
  type        = string
  description = "Path to SSH public key for bastion host"
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_ssh_ips" {
  type        = list(string)
  description = "List of IP addresses allowed to SSH to bastion"
  default     = ["0.0.0.0/0"]
}

# Backup configuration
variable "enable_backup" {
  type        = bool
  description = "Enable automated backups"
  default     = true
}

variable "backup_retention_days" {
  type        = number
  description = "Number of days to retain backups"
  default     = 30
}

# Monitoring configuration
variable "enable_monitoring" {
  type        = bool
  description = "Enable monitoring and alerting"
  default     = true
}
