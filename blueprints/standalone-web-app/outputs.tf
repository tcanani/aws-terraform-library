# =============================================================================
# Standalone Web App Blueprint - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.network.private_subnet_ids
}

output "data_subnet_ids" {
  description = "Data subnet IDs"
  value       = module.network.data_subnet_ids
}

# -----------------------------------------------------------------------------
# Web Tier
# -----------------------------------------------------------------------------

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.web.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB Route 53 zone ID (for DNS alias records)"
  value       = module.web.alb_zone_id
}

output "http_url" {
  description = "HTTP URL"
  value       = module.web.http_url
}

output "https_url" {
  description = "HTTPS URL (if certificate configured)"
  value       = module.web.https_url
}

output "asg_name" {
  description = "Auto Scaling Group name (null when using standalone EC2)"
  value       = module.web.asg_name
}

output "ec2_instance_id" {
  description = "EC2 instance ID (null when using ASG)"
  value       = module.web.ec2_instance_id
}

output "ec2_public_ip" {
  description = "EC2 public IP / EIP (null when using ASG)"
  value       = module.web.ec2_public_ip
}

# -----------------------------------------------------------------------------
# Database
# -----------------------------------------------------------------------------

output "database_endpoint" {
  description = "Database writer endpoint"
  value       = module.data.database_endpoint
}

output "database_reader_endpoint" {
  description = "Database reader endpoint"
  value       = module.data.database_reader_endpoint
}

output "database_port" {
  description = "Database port"
  value       = module.data.database_port
}

output "database_name" {
  description = "Database name"
  value       = module.data.database_name
}

output "database_secret_arn" {
  description = "ARN of the secret with the connection details. The password is in database_master_user_secret_arn, unless you set one"
  value       = module.data.database_secret_arn
}

output "database_master_user_secret_arn" {
  description = "ARN of the secret with the master username and password (null when database_master_password is set)"
  value       = module.data.database_master_user_secret_arn
}

# -----------------------------------------------------------------------------
# Cache
# -----------------------------------------------------------------------------

output "cache_endpoint" {
  description = "Cache primary endpoint"
  value       = module.data.cache_endpoint
}

output "cache_port" {
  description = "Cache port"
  value       = module.data.cache_port
}

output "cache_secret_arn" {
  description = "Cache credentials secret ARN"
  value       = module.data.cache_secret_arn
}

# -----------------------------------------------------------------------------
# Security Groups
# -----------------------------------------------------------------------------

output "security_group_ids" {
  description = "Map of all security group IDs"
  value       = module.network.security_group_ids
}

# -----------------------------------------------------------------------------
# Backup
# -----------------------------------------------------------------------------

output "backup_vault_arn" {
  description = "Backup vault ARN"
  value       = var.enable_backup ? module.backup[0].vault_arn : null
}

output "backup_plan_id" {
  description = "Backup plan ID"
  value       = var.enable_backup ? module.backup[0].plan_id : null
}

# -----------------------------------------------------------------------------
# Alarm SNS Topic
# -----------------------------------------------------------------------------

output "alarm_sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  value       = var.create_alarm_sns_topic ? module.alarm_sns_topic[0].arn : var.alarm_sns_topic_arn
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration summary for this blueprint"
  value = {
    blueprint      = "standalone-web-app"
    tier           = var.tier
    environment    = var.environment
    network        = module.network.config
    web            = module.web.config
    data           = module.data.config
    backup_enabled = var.enable_backup
    alarm_sns      = var.create_alarm_sns_topic
  }
}
