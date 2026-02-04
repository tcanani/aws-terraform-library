# =============================================================================
# ElastiCache Global Datastore Module - Outputs
# =============================================================================

output "id" {
  description = "Global replication group ID"
  value       = aws_elasticache_global_replication_group.this.id
}

output "arn" {
  description = "Global replication group ARN"
  value       = aws_elasticache_global_replication_group.this.arn
}

output "name" {
  description = "Global replication group ID suffix"
  value       = aws_elasticache_global_replication_group.this.global_replication_group_id_suffix
}

output "global_replication_group_id" {
  description = "Full global replication group ID"
  value       = aws_elasticache_global_replication_group.this.global_replication_group_id
}

output "secondary_replication_group_id" {
  description = "Secondary replication group ID"
  value       = var.create_secondary ? aws_elasticache_replication_group.secondary[0].id : null
}

output "secondary_endpoint" {
  description = "Secondary replication group primary endpoint"
  value       = var.create_secondary ? aws_elasticache_replication_group.secondary[0].primary_endpoint_address : null
}

output "config" {
  description = "Resolved configuration for this global datastore"
  value = {
    tier                   = var.tier
    secondary_created      = var.create_secondary
    secondary_num_clusters = var.secondary_num_cache_clusters
    secondary_node_type    = var.secondary_node_type
  }
}
