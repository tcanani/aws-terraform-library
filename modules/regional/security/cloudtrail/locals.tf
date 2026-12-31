# =============================================================================
# CloudTrail Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      is_multi_region               = false
      enable_cloudwatch_logs        = false
      cloudwatch_log_retention_days = 1
      log_retention_days            = 1
      enable_s3_data_events         = false
      enable_lambda_data_events     = false
      enable_insight_selectors      = false
    }
    starter = {
      is_multi_region               = false
      enable_cloudwatch_logs        = false
      cloudwatch_log_retention_days = 7
      log_retention_days            = 90
      enable_s3_data_events         = false
      enable_lambda_data_events     = false
      enable_insight_selectors      = false
    }
    standard = {
      is_multi_region               = true
      enable_cloudwatch_logs        = true
      cloudwatch_log_retention_days = 30
      log_retention_days            = 365
      enable_s3_data_events         = false
      enable_lambda_data_events     = false
      enable_insight_selectors      = true
    }
    enterprise = {
      is_multi_region               = true
      enable_cloudwatch_logs        = true
      cloudwatch_log_retention_days = 90
      log_retention_days            = 730
      enable_s3_data_events         = true
      enable_lambda_data_events     = true
      enable_insight_selectors      = true
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  is_multi_region               = coalesce(var.is_multi_region, local.tier_config.is_multi_region)
  enable_cloudwatch_logs        = coalesce(var.enable_cloudwatch_logs, local.tier_config.enable_cloudwatch_logs)
  cloudwatch_log_retention_days = coalesce(var.cloudwatch_log_retention_days, local.tier_config.cloudwatch_log_retention_days)
  log_retention_days            = coalesce(var.log_retention_days, local.tier_config.log_retention_days)
  enable_s3_data_events         = coalesce(var.enable_s3_data_events, local.tier_config.enable_s3_data_events)
  enable_lambda_data_events     = coalesce(var.enable_lambda_data_events, local.tier_config.enable_lambda_data_events)
  enable_insight_selectors      = coalesce(var.enable_insight_selectors, local.tier_config.enable_insight_selectors)

  # ---------------------------------------------------------------------------
  # Derived values
  # ---------------------------------------------------------------------------
  trail_name     = "${var.name}-${var.environment}-trail"
  trail_arn      = "arn:aws:cloudtrail:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:trail/${local.trail_name}"
  bucket_name    = var.s3_bucket_name != null ? var.s3_bucket_name : "${var.name}-${var.environment}-cloudtrail-logs"
  log_group_name = var.cloudwatch_log_group_name != null ? var.cloudwatch_log_group_name : "/aws/cloudtrail/${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "cloudtrail"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
