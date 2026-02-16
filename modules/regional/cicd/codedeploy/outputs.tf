# =============================================================================
# CodeDeploy Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "CodeDeploy application ID"
  value       = local.enabled ? aws_codedeploy_app.this[0].id : ""
}

output "arn" {
  description = "CodeDeploy deployment group ARN"
  value       = local.enabled ? aws_codedeploy_deployment_group.this[0].arn : ""
}

output "name" {
  description = "CodeDeploy application name"
  value       = local.enabled ? aws_codedeploy_app.this[0].name : ""
}

# -----------------------------------------------------------------------------
# Additional Outputs
# -----------------------------------------------------------------------------

output "deployment_group_name" {
  description = "CodeDeploy deployment group name"
  value       = local.enabled ? aws_codedeploy_deployment_group.this[0].deployment_group_name : ""
}

output "service_role_arn" {
  description = "CodeDeploy IAM service role ARN"
  value       = local.enabled ? aws_iam_role.codedeploy[0].arn : ""
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this CodeDeploy application"
  value = {
    enabled                     = local.enabled
    compute_platform            = var.compute_platform
    deployment_type             = local.deployment_type
    deployment_option           = local.deployment_option
    minimum_healthy_hosts_type  = local.minimum_healthy_hosts_type
    minimum_healthy_hosts_value = local.minimum_healthy_hosts_value
    auto_rollback               = local.auto_rollback
    deployment_group_name       = local.enabled ? aws_codedeploy_deployment_group.this[0].deployment_group_name : ""
    service_role_arn            = local.enabled ? aws_iam_role.codedeploy[0].arn : ""
  }
}
