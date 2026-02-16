# =============================================================================
# CI/CD Stack Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# CodeBuild
# -----------------------------------------------------------------------------

output "codebuild_project_name" {
  description = "CodeBuild project name"
  value       = local.enabled ? module.codebuild[0].name : null
}

output "codebuild_project_arn" {
  description = "CodeBuild project ARN"
  value       = local.enabled ? module.codebuild[0].arn : null
}

output "codebuild_role_arn" {
  description = "CodeBuild IAM service role ARN"
  value       = local.enabled ? module.codebuild[0].service_role_arn : null
}

# -----------------------------------------------------------------------------
# CodePipeline
# -----------------------------------------------------------------------------

output "pipeline_name" {
  description = "CodePipeline pipeline name"
  value       = local.enabled && local.create_pipeline ? module.codepipeline[0].name : null
}

output "pipeline_arn" {
  description = "CodePipeline pipeline ARN"
  value       = local.enabled && local.create_pipeline ? module.codepipeline[0].arn : null
}

output "artifact_bucket_name" {
  description = "S3 artifact bucket name"
  value       = local.enabled && local.create_pipeline ? module.codepipeline[0].artifact_bucket_name : null
}

# -----------------------------------------------------------------------------
# CodeDeploy
# -----------------------------------------------------------------------------

output "codedeploy_app_name" {
  description = "CodeDeploy application name"
  value       = local.enabled && local.create_deploy ? module.codedeploy[0].name : null
}

output "codedeploy_group_name" {
  description = "CodeDeploy deployment group name"
  value       = local.enabled && local.create_deploy ? module.codedeploy[0].deployment_group_name : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this CI/CD stack"
  value = {
    tier            = var.tier
    enabled         = local.enabled
    create_pipeline = local.create_pipeline
    create_deploy   = local.create_deploy
    kms_key_arn     = var.kms_key_arn
  }
}
