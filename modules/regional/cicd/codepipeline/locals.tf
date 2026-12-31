# =============================================================================
# CodePipeline Module - Locals (Tier Resolution)
# =============================================================================

data "aws_caller_identity" "current" {}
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
