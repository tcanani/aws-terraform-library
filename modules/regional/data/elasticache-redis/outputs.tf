# =============================================================================
# ElastiCache Redis Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Replication Group
# -----------------------------------------------------------------------------

output "id" {
  description = "Replication group ID"
  value       = aws_elasticache_replication_group.this.id
}

output "arn" {
  description = "Replication group ARN"
  value       = aws_elasticache_replication_group.this.arn
}

output "name" {
  description = "Replication group ID (alias for id)"
  value       = aws_elasticache_replication_group.this.replication_group_id
}

output "replication_group_id" {
  description = "Replication group ID"
  value       = aws_elasticache_replication_group.this.replication_group_id
}

# -----------------------------------------------------------------------------
# Endpoints
# -----------------------------------------------------------------------------

output "primary_endpoint_address" {
  description = "Primary endpoint address (for non-cluster mode)"
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
}

output "reader_endpoint_address" {
  description = "Reader endpoint address (for non-cluster mode)"
  value       = aws_elasticache_replication_group.this.reader_endpoint_address
}

output "configuration_endpoint_address" {
  description = "Configuration endpoint address (for cluster mode)"
  value       = aws_elasticache_replication_group.this.configuration_endpoint_address
}

output "port" {
  description = "Redis port"
  value       = var.port
}

# -----------------------------------------------------------------------------
# Connection
# -----------------------------------------------------------------------------

output "endpoint" {
  description = "Primary endpoint (address:port)"
  value = local.cluster_mode_enabled ? (
    "${aws_elasticache_replication_group.this.configuration_endpoint_address}:${var.port}"
    ) : (
    "${aws_elasticache_replication_group.this.primary_endpoint_address}:${var.port}"
  )
}

output "connection_url" {
  description = "Connection URL (without auth token), rediss:// when transit encryption is on"
  value = local.cluster_mode_enabled ? (
    "${local.url_scheme}://${aws_elasticache_replication_group.this.configuration_endpoint_address}:${var.port}"
    ) : (
    "${local.url_scheme}://${aws_elasticache_replication_group.this.primary_endpoint_address}:${var.port}"
  )
}

# -----------------------------------------------------------------------------
# Security
# -----------------------------------------------------------------------------

output "auth_token" {
  description = "Auth token (if transit encryption enabled)"
  value       = local.auth_token
  sensitive   = true
}

output "auth_token_enabled" {
  description = "Whether auth token is enabled"
  value       = var.transit_encryption_enabled
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this cluster"
  value = {
    tier                       = var.tier
    node_type                  = local.node_type
    cluster_mode_enabled       = local.cluster_mode_enabled
    num_cache_nodes            = local.cluster_mode_enabled ? null : local.num_cache_nodes
    num_node_groups            = local.cluster_mode_enabled ? local.num_node_groups : null
    replicas_per_node_group    = local.cluster_mode_enabled ? local.replicas_per_node_group : null
    multi_az_enabled           = local.multi_az_enabled
    automatic_failover_enabled = local.automatic_failover_enabled
    snapshot_retention_limit   = local.snapshot_retention_limit
    at_rest_encryption         = var.at_rest_encryption_enabled
    transit_encryption         = var.transit_encryption_enabled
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
  description = "Subnet group name"
  value       = aws_elasticache_subnet_group.this.name
}

output "parameter_group_name" {
  description = "Parameter group name"
  value       = aws_elasticache_parameter_group.this.name
}
