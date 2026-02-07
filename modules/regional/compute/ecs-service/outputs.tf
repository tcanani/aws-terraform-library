# =============================================================================
# ECS Service Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "ECS service ID"
  value       = aws_ecs_service.this.id
}

output "arn" {
  description = "ECS service ARN"
  value       = aws_ecs_service.this.arn
}

output "name" {
  description = "ECS service name"
  value       = aws_ecs_service.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this ECS service"
  value = {
    task_definition_arn     = aws_ecs_task_definition.this.arn
    task_execution_role_arn = local.task_execution_role_arn
    task_role_arn           = local.task_role_arn
    log_group_name          = aws_cloudwatch_log_group.this.name
  }
}
