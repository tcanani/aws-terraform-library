# =============================================================================
# GuardDuty Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enable_s3_protection          = false
      enable_malware_protection     = false
      enable_runtime_monitoring     = false
      enable_eks_runtime_monitoring = false
      enable_lambda_protection      = false
      finding_publishing_frequency  = "SIX_HOURS"
    }
    starter = {
      enable_s3_protection          = false
      enable_malware_protection     = false
      enable_runtime_monitoring     = false
      enable_eks_runtime_monitoring = false
      enable_lambda_protection      = false
      finding_publishing_frequency  = "SIX_HOURS"
    }
    standard = {
      enable_s3_protection          = true
      enable_malware_protection     = false
      enable_runtime_monitoring     = false
      enable_eks_runtime_monitoring = false
      enable_lambda_protection      = false
      finding_publishing_frequency  = "ONE_HOUR"
    }
    enterprise = {
      enable_s3_protection          = true
      enable_malware_protection     = true
      enable_runtime_monitoring     = true
      enable_eks_runtime_monitoring = true
      enable_lambda_protection      = true
      finding_publishing_frequency  = "FIFTEEN_MINUTES"
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_s3_protection          = coalesce(var.enable_s3_protection, local.tier_config.enable_s3_protection)
  enable_malware_protection     = coalesce(var.enable_malware_protection, local.tier_config.enable_malware_protection)
  enable_runtime_monitoring     = coalesce(var.enable_runtime_monitoring, local.tier_config.enable_runtime_monitoring)
  enable_eks_runtime_monitoring = coalesce(var.enable_eks_runtime_monitoring, local.tier_config.enable_eks_runtime_monitoring)
  enable_lambda_protection      = coalesce(var.enable_lambda_protection, local.tier_config.enable_lambda_protection)
  finding_publishing_frequency  = coalesce(var.finding_publishing_frequency, local.tier_config.finding_publishing_frequency)

  # Severity numeric mapping for EventBridge rule
  severity_map = {
    LOW    = 1
    MEDIUM = 4
    HIGH   = 7
  }
  min_severity = local.severity_map[var.notification_severity_filter]

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "guardduty"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
