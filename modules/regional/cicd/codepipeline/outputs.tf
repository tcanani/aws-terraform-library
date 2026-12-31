# =============================================================================
# CodePipeline Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "CodePipeline pipeline ID"
  value       = local.enabled ? aws_codepipeline.this[0].id : ""
}

output "arn" {
  description = "CodePipeline pipeline ARN"
  value       = local.enabled ? aws_codepipeline.this[0].arn : ""
}

output "name" {
  description = "CodePipeline pipeline name"
  value       = local.enabled ? aws_codepipeline.this[0].name : ""
}

# -----------------------------------------------------------------------------
# Additional Outputs
# -----------------------------------------------------------------------------

output "artifact_bucket_name" {
  description = "S3 artifact bucket name"
  value       = local.enabled && local.create_artifact_bucket ? aws_s3_bucket.artifacts[0].id : var.artifact_bucket_name
}

output "artifact_bucket_arn" {
  description = "S3 artifact bucket ARN"
  value       = local.enabled && local.create_artifact_bucket ? aws_s3_bucket.artifacts[0].arn : (var.artifact_bucket_name != null ? local.artifact_bucket_arn : "")
}

output "service_role_arn" {
  description = "CodePipeline IAM service role ARN"
  value       = local.enabled ? aws_iam_role.codepipeline[0].arn : ""
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this CodePipeline"
  value = {
    enabled                = local.enabled
    create_artifact_bucket = local.create_artifact_bucket
    pipeline_type          = local.pipeline_type
    execution_mode         = local.execution_mode
    artifact_bucket_name   = local.enabled && local.create_artifact_bucket ? aws_s3_bucket.artifacts[0].id : var.artifact_bucket_name
    service_role_arn       = local.enabled ? aws_iam_role.codepipeline[0].arn : ""
  }
}
