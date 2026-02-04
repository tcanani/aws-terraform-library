# =============================================================================
# RDS Global Cluster Module - Outputs
# =============================================================================

output "id" {
  description = "Global cluster identifier"
  value       = aws_rds_global_cluster.this.id
}

output "arn" {
  description = "Global cluster ARN"
  value       = aws_rds_global_cluster.this.arn
}

output "name" {
  description = "Global cluster identifier"
  value       = aws_rds_global_cluster.this.global_cluster_identifier
}

output "secondary_cluster_id" {
  description = "Secondary cluster identifier"
  value       = var.create_secondary_cluster ? aws_rds_cluster.secondary[0].id : null
}

output "secondary_cluster_arn" {
  description = "Secondary cluster ARN"
  value       = var.create_secondary_cluster ? aws_rds_cluster.secondary[0].arn : null
}

output "secondary_cluster_endpoint" {
  description = "Secondary cluster writer endpoint"
  value       = var.create_secondary_cluster ? aws_rds_cluster.secondary[0].endpoint : null
}

output "secondary_cluster_reader_endpoint" {
  description = "Secondary cluster reader endpoint"
  value       = var.create_secondary_cluster ? aws_rds_cluster.secondary[0].reader_endpoint : null
}

output "secondary_cluster_port" {
  description = "Secondary cluster port"
  value       = var.create_secondary_cluster ? aws_rds_cluster.secondary[0].port : null
}

output "config" {
  description = "Resolved configuration for this global cluster"
  value = {
    tier                     = var.tier
    engine                   = var.engine
    deletion_protection      = var.deletion_protection
    secondary_cluster        = var.create_secondary_cluster
    secondary_instances      = var.secondary_instance_count
    secondary_instance_class = var.secondary_instance_class
  }
}
