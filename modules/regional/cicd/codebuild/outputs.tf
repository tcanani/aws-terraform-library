# =============================================================================
# CodeBuild Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "CodeBuild project ID"
  value       = aws_codebuild_project.this.id
}

output "arn" {
  description = "CodeBuild project ARN"
  value       = aws_codebuild_project.this.arn
}

output "name" {
  description = "CodeBuild project name"
  value       = aws_codebuild_project.this.name
}

# -----------------------------------------------------------------------------
# Additional Outputs
# -----------------------------------------------------------------------------

output "service_role_arn" {
  description = "CodeBuild IAM service role ARN"
  value       = aws_iam_role.codebuild.arn
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this CodeBuild project"
  value = {
    build_compute_type     = local.build_compute_type
    build_timeout          = local.build_timeout
    queued_timeout         = local.queued_timeout
    privileged_mode        = local.privileged_mode
    concurrent_build_limit = local.concurrent_build_limit
    log_group_name         = aws_cloudwatch_log_group.this.name
    log_retention_days     = local.log_retention_days
    service_role_arn       = aws_iam_role.codebuild.arn
  }
}
