# =============================================================================
# WAF Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enable_common_rules     = false
      enable_known_bad_inputs = false
      enable_sql_injection    = false
      enable_bot_control      = false
      enable_rate_limiting    = false
      rate_limit              = 2000
      logging_enabled         = false
    }
    starter = {
      enable_common_rules     = false
      enable_known_bad_inputs = false
      enable_sql_injection    = false
      enable_bot_control      = false
      enable_rate_limiting    = false
      rate_limit              = 2000
      logging_enabled         = false
    }
    standard = {
      enable_common_rules     = true
      enable_known_bad_inputs = true
      enable_sql_injection    = true
      enable_bot_control      = false
      enable_rate_limiting    = true
      rate_limit              = 2000
      logging_enabled         = true
    }
    enterprise = {
      enable_common_rules     = true
      enable_known_bad_inputs = true
      enable_sql_injection    = true
      enable_bot_control      = true
      enable_rate_limiting    = true
      rate_limit              = 1000
      logging_enabled         = true
    }
  }

  defaults = {
    enable_common_rules     = true
    enable_known_bad_inputs = true
    enable_sql_injection    = true
    enable_bot_control      = false
    enable_rate_limiting    = true
    rate_limit              = 2000
    logging_enabled         = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_common_rules     = coalesce(var.enable_common_rules, local.tier_config.enable_common_rules)
  enable_known_bad_inputs = coalesce(var.enable_known_bad_inputs, local.tier_config.enable_known_bad_inputs)
  enable_sql_injection    = coalesce(var.enable_sql_injection, local.tier_config.enable_sql_injection)
  enable_bot_control      = coalesce(var.enable_bot_control, local.tier_config.enable_bot_control)
  enable_rate_limiting    = coalesce(var.enable_rate_limiting, local.tier_config.enable_rate_limiting)
  rate_limit              = coalesce(var.rate_limit, local.tier_config.rate_limit)
  logging_enabled         = coalesce(var.logging_enabled, local.tier_config.logging_enabled) && length(var.log_destination_arns) > 0

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix  = "${var.name}-${var.environment}"
  web_acl_name = "${local.name_prefix}-waf"

  # ---------------------------------------------------------------------------
  # IP Sets
  # ---------------------------------------------------------------------------
  has_ip_allowlist  = length(var.ip_allowlist) > 0
  has_ip_blocklist  = length(var.ip_blocklist) > 0
  has_geo_blocklist = length(var.geo_blocklist) > 0
  has_geo_allowlist = length(var.geo_allowlist) > 0

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "waf"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
