# =============================================================================
# RDS Aurora Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Cluster
# -----------------------------------------------------------------------------

output "id" {
  description = "Cluster identifier"
  value       = aws_rds_cluster.this.id
}

output "arn" {
  description = "Cluster ARN"
  value       = aws_rds_cluster.this.arn
}

output "name" {
  description = "Cluster identifier (alias for id)"
  value       = aws_rds_cluster.this.cluster_identifier
}

output "cluster_identifier" {
  description = "Cluster identifier"
  value       = aws_rds_cluster.this.cluster_identifier
}

output "cluster_resource_id" {
  description = "Cluster resource ID"
  value       = aws_rds_cluster.this.cluster_resource_id
}

# -----------------------------------------------------------------------------
# Endpoints
# -----------------------------------------------------------------------------

output "endpoint" {
  description = "Writer endpoint"
  value       = aws_rds_cluster.this.endpoint
}

output "reader_endpoint" {
  description = "Reader endpoint"
  value       = aws_rds_cluster.this.reader_endpoint
}

output "port" {
  description = "Database port"
  value       = aws_rds_cluster.this.port
}

# -----------------------------------------------------------------------------
# Database
# -----------------------------------------------------------------------------

output "database_name" {
  description = "Database name"
  value       = aws_rds_cluster.this.database_name
}

output "master_username" {
  description = "Master username"
  value       = aws_rds_cluster.this.master_username
  sensitive   = true
}

output "master_password" {
  description = "Master password (null when RDS manages it)"
  value       = local.master_password
  sensitive   = true
}

output "master_user_secret_arn" {
  description = "ARN of the secret with the username and password (null unless RDS manages the password)"
  value       = local.manage_password ? one(aws_rds_cluster.this.master_user_secret[*].secret_arn) : null
}

# -----------------------------------------------------------------------------
# Instances
# -----------------------------------------------------------------------------

output "instance_ids" {
  description = "List of instance identifiers"
  value       = aws_rds_cluster_instance.this[*].id
}

output "instance_arns" {
  description = "List of instance ARNs"
  value       = aws_rds_cluster_instance.this[*].arn
}

output "instance_endpoints" {
  description = "List of instance endpoints"
  value       = aws_rds_cluster_instance.this[*].endpoint
}

# -----------------------------------------------------------------------------
# Connection
# -----------------------------------------------------------------------------

output "connection_string" {
  description = "PostgreSQL/MySQL connection string (without password)"
  value = local.is_postgresql ? (
    "postgresql://${aws_rds_cluster.this.master_username}@${aws_rds_cluster.this.endpoint}:${aws_rds_cluster.this.port}/${aws_rds_cluster.this.database_name}"
    ) : (
    "mysql://${aws_rds_cluster.this.master_username}@${aws_rds_cluster.this.endpoint}:${aws_rds_cluster.this.port}/${aws_rds_cluster.this.database_name}"
  )
  sensitive = true
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this cluster"
  value = {
    tier                         = var.tier
    engine                       = var.engine
    engine_mode                  = local.engine_mode
    instance_class               = local.instance_class
    instance_count               = local.instance_count
    serverless_min_capacity      = local.is_serverless ? local.serverless_min_capacity : null
    serverless_max_capacity      = local.is_serverless ? local.serverless_max_capacity : null
    multi_az                     = local.multi_az
    backup_retention_period      = local.backup_retention_period
    deletion_protection          = local.deletion_protection
    performance_insights_enabled = local.performance_insights_enabled
    storage_encrypted            = var.storage_encrypted
  }
}

# -----------------------------------------------------------------------------
# For Other Modules
# -----------------------------------------------------------------------------

output "security_group_ids" {
  description = "Security group IDs (passthrough)"
  value       = var.security_group_ids
}

output "subnet_group_name" {
  description = "DB subnet group name"
  value       = aws_db_subnet_group.this.name
}
