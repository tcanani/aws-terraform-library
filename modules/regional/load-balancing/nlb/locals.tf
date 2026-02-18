# =============================================================================
# NLB Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enable_cross_zone_load_balancing = false
      enable_deletion_protection       = false
      enable_access_logs               = false
    }
    starter = {
      enable_cross_zone_load_balancing = false
      enable_deletion_protection       = false
      enable_access_logs               = false
    }
    standard = {
      enable_cross_zone_load_balancing = true
      enable_deletion_protection       = false
      enable_access_logs               = false
    }
    enterprise = {
      enable_cross_zone_load_balancing = true
      enable_deletion_protection       = true
      enable_access_logs               = true
    }
  }

  defaults = {
    enable_cross_zone_load_balancing = false
    enable_deletion_protection       = false
    enable_access_logs               = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_cross_zone_load_balancing = coalesce(var.enable_cross_zone_load_balancing, local.tier_config.enable_cross_zone_load_balancing)
  enable_deletion_protection       = coalesce(var.enable_deletion_protection, local.tier_config.enable_deletion_protection)
  enable_access_logs               = coalesce(var.enable_access_logs, local.tier_config.enable_access_logs)

  # ---------------------------------------------------------------------------
  # Access Logs
  # ---------------------------------------------------------------------------
  access_logs_enabled = local.enable_access_logs && var.access_logs_bucket != null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  nlb_name    = "${local.name_prefix}-nlb"

  # NLB name has max 32 chars, truncate if needed
  nlb_name_truncated = substr(local.nlb_name, 0, min(32, length(local.nlb_name)))

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "nlb"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
