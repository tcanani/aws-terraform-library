# =============================================================================
# API Gateway Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enable_access_logs     = false
      auto_deploy            = true
      throttling_burst_limit = 10
      throttling_rate_limit  = 20
    }
    starter = {
      enable_access_logs     = false
      auto_deploy            = true
      throttling_burst_limit = 50
      throttling_rate_limit  = 100
    }
    standard = {
      enable_access_logs     = true
      auto_deploy            = true
      throttling_burst_limit = 500
      throttling_rate_limit  = 1000
    }
    enterprise = {
      enable_access_logs     = true
      auto_deploy            = true
      throttling_burst_limit = 2500
      throttling_rate_limit  = 5000
    }
  }

  defaults = {
    enable_access_logs     = false
    auto_deploy            = true
    throttling_burst_limit = 50
    throttling_rate_limit  = 100
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_access_logs     = coalesce(var.enable_access_logs, local.tier_config.enable_access_logs)
  auto_deploy            = coalesce(var.auto_deploy, local.tier_config.auto_deploy)
  throttling_burst_limit = coalesce(var.throttling_burst_limit, local.tier_config.throttling_burst_limit)
  throttling_rate_limit  = coalesce(var.throttling_rate_limit, local.tier_config.throttling_rate_limit)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  description = coalesce(
    var.description,
    "HTTP API for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "api-gateway"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
