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

  # AWS allows 32 characters and no hyphen at the end. The hash keeps two long
  # names that start alike from becoming the same.
  nlb_name_short = length(local.nlb_name) <= 32 ? local.nlb_name : "${trimsuffix(substr(local.nlb_name, 0, 27), "-")}-${substr(sha256(local.nlb_name), 0, 4)}"

  target_group_names = {
    for key in keys(var.target_groups) : key => (
      length("${local.name_prefix}-${key}") <= 32 ? "${local.name_prefix}-${key}" :
      "${trimsuffix(substr("${local.name_prefix}-${key}", 0, 27), "-")}-${substr(sha256("${local.name_prefix}-${key}"), 0, 4)}"
    )
  }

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
