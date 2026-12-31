# =============================================================================
# CodeBuild Module - Locals (Tier Resolution)
# =============================================================================

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      build_compute_type     = "BUILD_GENERAL1_SMALL"
      build_timeout          = 60
      queued_timeout         = 480
      privileged_mode        = false
      concurrent_build_limit = 1
      log_retention_days     = 7
    }
    starter = {
      build_compute_type     = "BUILD_GENERAL1_SMALL"
      build_timeout          = 60
      queued_timeout         = 480
      privileged_mode        = true
      concurrent_build_limit = 1
      log_retention_days     = 14
    }
    standard = {
      build_compute_type     = "BUILD_GENERAL1_MEDIUM"
      build_timeout          = 120
      queued_timeout         = 480
      privileged_mode        = true
      concurrent_build_limit = 5
      log_retention_days     = 30
    }
    enterprise = {
      build_compute_type     = "BUILD_GENERAL1_LARGE"
      build_timeout          = 480
      queued_timeout         = 480
      privileged_mode        = true
      concurrent_build_limit = 20
      log_retention_days     = 90
    }
  }

  defaults    = local.tier_defaults.starter
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  build_compute_type     = coalesce(var.build_compute_type, local.tier_config.build_compute_type)
  build_timeout          = coalesce(var.build_timeout, local.tier_config.build_timeout)
  queued_timeout         = coalesce(var.queued_timeout, local.tier_config.queued_timeout)
  privileged_mode        = coalesce(var.privileged_mode, local.tier_config.privileged_mode)
  concurrent_build_limit = coalesce(var.concurrent_build_limit, local.tier_config.concurrent_build_limit)
  log_retention_days     = coalesce(var.log_retention_days, local.tier_config.log_retention_days)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix    = "${var.name}-${var.environment}"
  project_name   = local.name_prefix
  log_group_name = "/aws/codebuild/${local.name_prefix}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "codebuild"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # Buckets that the builds may read and write
  bucket_arns = concat(
    var.bucket_arns,
    var.artifact_type == "S3" && var.artifact_location != null ? ["arn:aws:s3:::${split("/", var.artifact_location)[0]}"] : []
  )
}
