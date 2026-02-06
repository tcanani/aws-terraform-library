# =============================================================================
# Container Tier Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# ECR
# -----------------------------------------------------------------------------

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = var.create_ecr ? module.ecr[0].config.repository_url : null
}

output "ecr_repository_arn" {
  description = "ECR repository ARN"
  value       = var.create_ecr ? module.ecr[0].arn : null
}

# -----------------------------------------------------------------------------
# ECS Cluster
# -----------------------------------------------------------------------------

output "cluster_id" {
  description = "ECS cluster ID"
  value       = module.ecs_cluster.id
}

output "cluster_arn" {
  description = "ECS cluster ARN"
  value       = module.ecs_cluster.arn
}

output "cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs_cluster.name
}

# -----------------------------------------------------------------------------
# ECS Service
# -----------------------------------------------------------------------------

output "service_id" {
  description = "ECS service ID"
  value       = module.ecs_service.id
}

output "service_name" {
  description = "ECS service name"
  value       = module.ecs_service.name
}

output "task_definition_arn" {
  description = "Task definition ARN"
  value       = module.ecs_service.config.task_definition_arn
}

output "log_group_name" {
  description = "CloudWatch log group name for the service"
  value       = module.ecs_service.config.log_group_name
}

# -----------------------------------------------------------------------------
# VPC Endpoints
# -----------------------------------------------------------------------------

output "vpc_endpoint_ids" {
  description = "VPC endpoint IDs"
  value       = var.enable_vpc_endpoints ? module.vpc_endpoints[0].config : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this container tier"
  value = {
    tier               = var.tier
    ecr_enabled        = var.create_ecr
    vpc_endpoints      = var.enable_vpc_endpoints
    desired_count      = local.desired_count
    enable_autoscaling = local.enable_autoscaling
    target_group       = var.target_group_arn != null
  }
}
