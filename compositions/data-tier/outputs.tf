# =============================================================================
# Data Tier Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Database
# -----------------------------------------------------------------------------

output "database_id" {
  description = "Database cluster ID"
  value       = var.create_database ? module.database[0].id : null
}

output "database_arn" {
  description = "Database cluster ARN"
  value       = var.create_database ? module.database[0].arn : null
}

output "database_endpoint" {
  description = "Database writer endpoint"
  value       = var.create_database ? module.database[0].endpoint : null
}

output "database_reader_endpoint" {
  description = "Database reader endpoint"
  value       = var.create_database ? module.database[0].reader_endpoint : null
}

output "database_port" {
  description = "Database port"
  value       = var.create_database ? module.database[0].port : null
}

output "database_name" {
  description = "Database name"
  value       = var.create_database ? module.database[0].database_name : null
}

output "database_master_username" {
  description = "Database master username"
  value       = var.create_database ? module.database[0].master_username : null
  sensitive   = true
}

output "database_master_user_secret_arn" {
  description = "ARN of the secret with the master username and password (null when database_master_password is set)"
  value       = var.create_database ? module.database[0].master_user_secret_arn : null
}

output "database_master_password" {
  description = "Database master password (null when RDS manages it)"
  value       = var.create_database ? module.database[0].master_password : null
  sensitive   = true
}

output "database_connection_string" {
  description = "Database connection string"
  value       = var.create_database ? module.database[0].connection_string : null
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Cache
# -----------------------------------------------------------------------------

output "cache_id" {
  description = "Cache replication group ID"
  value       = var.create_cache ? module.cache[0].id : null
}

output "cache_arn" {
  description = "Cache replication group ARN"
  value       = var.create_cache ? module.cache[0].arn : null
}

output "cache_endpoint" {
  description = "Cache primary endpoint"
  value       = var.create_cache ? module.cache[0].endpoint : null
}

output "cache_port" {
  description = "Cache port"
  value       = var.create_cache ? module.cache[0].port : null
}

output "cache_auth_token" {
  description = "Cache auth token"
  value       = var.create_cache ? module.cache[0].auth_token : null
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Secrets
# -----------------------------------------------------------------------------

output "database_secret_arn" {
  description = "ARN of the secret with the connection details. The password is in database_master_user_secret_arn, unless you set one"
  value       = var.create_database && var.create_secrets ? module.database_secret[0].arn : null
}

output "database_secret_name" {
  description = "Database credentials secret name"
  value       = var.create_database && var.create_secrets ? module.database_secret[0].name : null
}

output "cache_secret_arn" {
  description = "Cache credentials secret ARN"
  value       = var.create_cache && var.create_secrets ? module.cache_secret[0].arn : null
}

output "cache_secret_name" {
  description = "Cache credentials secret name"
  value       = var.create_cache && var.create_secrets ? module.cache_secret[0].name : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this data tier"
  value = {
    tier                         = var.tier
    database_enabled             = var.create_database
    database_engine              = var.database_engine
    database_serverless          = local.database_serverless
    database_instance_count      = local.database_instance_count
    database_deletion_protection = local.database_deletion_protection
    cache_enabled                = var.create_cache
    cache_cluster_mode           = local.cache_cluster_mode
    secrets_enabled              = var.create_secrets
  }
}
