output "prefix" {
  description = "Base prefix for resource names"
  value       = local.prefix
}

output "names" {
  description = "Map of standardized resource names"
  value       = local.names
}

# Individual outputs for convenience
output "vpc_name" {
  value = local.names.vpc
}

output "alb_name" {
  value = local.names.alb
}

output "rds_cluster_name" {
  value = local.names.rds_cluster
}

output "log_group_prefix" {
  value = local.names.log_group
}
