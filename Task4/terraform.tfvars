# terraform.tfvars - значения переменных для конкретного окружения

# Environment
environment = "dev"

# Yandex Cloud Configuration
yc_cloud_id  = "your-cloud-id"
yc_folder_id = "your-folder-id"
yc_zone      = "ru-central1-a"
zones        = ["ru-central1-a", "ru-central1-b"]

# Database Configuration  
db_username = "admin"
db_password = "secure-password-123"

# Kubernetes Configuration
k8s_version        = "1.28"
k8s_node_count     = 2
k8s_node_disk_size = 64
k8s_node_cores     = 4
k8s_node_memory    = 8

# Network Configuration
enable_nat = true

# Security Configuration
allowed_ssh_ips = ["192.168.1.0/24", "10.0.0.0/8"]

# Backup Configuration
enable_backup         = true
backup_retention_days = 14

# Monitoring Configuration
enable_monitoring = true
