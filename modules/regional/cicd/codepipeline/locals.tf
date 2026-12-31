# =============================================================================
# CodePipeline Module - Locals (Tier Resolution)
# =============================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled                = false
      create_artifact_bucket = true
      pipeline_type          = "V2"
      execution_mode         = "QUEUED"
    }
    starter = {
      enabled                = true
      create_artifact_bucket = true
      pipeline_type          = "V2"
      execution_mode         = "QUEUED"
    }
    standard = {
      enabled                = true
      create_artifact_bucket = true
      pipeline_type          = "V2"
      execution_mode         = "QUEUED"
    }
    enterprise = {
      enabled                = true
      create_artifact_bucket = true
      pipeline_type          = "V2"
      execution_mode         = "QUEUED"
    }
  }

  defaults    = local.tier_defaults.starter
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Targets of the stages, for the permissions of the role
  # ---------------------------------------------------------------------------
  region_account = "${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}"
  actions        = flatten([for stage in var.stages : stage.actions])

  codebuild_projects      = distinct([for a in local.actions : a.configuration.ProjectName if a.provider == "CodeBuild"])
  codedeploy_applications = distinct([for a in local.actions : a.configuration.ApplicationName if contains(["CodeDeploy", "CodeDeployToECS"], a.provider)])
  ecs_services            = distinct([for a in local.actions : "${a.configuration.ClusterName}/${a.configuration.ServiceName}" if a.provider == "ECS"])
  deploys_to_ecs          = anytrue([for a in local.actions : contains(["ECS", "CodeDeployToECS"], a.provider)])
  lambda_functions        = distinct([for a in local.actions : a.configuration.FunctionName if a.provider == "Lambda"])
  approval_topics         = distinct([for a in local.actions : a.configuration.NotificationArn if a.category == "Approval" && contains(keys(a.configuration), "NotificationArn")])

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enabled                = coalesce(var.enabled, local.tier_config.enabled)
  create_artifact_bucket = coalesce(var.create_artifact_bucket, local.tier_config.create_artifact_bucket)
  pipeline_type          = coalesce(var.pipeline_type, local.tier_config.pipeline_type)
  execution_mode         = coalesce(var.execution_mode, local.tier_config.execution_mode)

  # Artifact bucket resolution
  artifact_bucket_name = local.create_artifact_bucket ? "${local.name_prefix}-pipeline-artifacts-${data.aws_caller_identity.current.account_id}" : var.artifact_bucket_name
  artifact_bucket_arn  = "arn:aws:s3:::${local.artifact_bucket_name}"

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix   = "${var.name}-${var.environment}"
  pipeline_name = local.name_prefix

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "codepipeline"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
