# =============================================================================
# Route 53 Zones Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enable_query_logging     = false
      query_log_retention_days = 1
    }
    starter = {
      enable_query_logging     = false
      query_log_retention_days = 7
    }
    standard = {
      enable_query_logging     = true
      query_log_retention_days = 30
    }
    enterprise = {
      enable_query_logging     = true
      query_log_retention_days = 90
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_query_logging     = coalesce(var.enable_query_logging, local.tier_config.enable_query_logging)
  query_log_retention_days = coalesce(var.query_log_retention_days, local.tier_config.query_log_retention_days)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # Determine the first zone for standard outputs (public takes precedence)
  public_zone_keys  = keys(var.public_zones)
  private_zone_keys = keys(var.private_zones)

  first_public_zone_key  = length(local.public_zone_keys) > 0 ? local.public_zone_keys[0] : null
  first_private_zone_key = length(local.private_zone_keys) > 0 ? local.private_zone_keys[0] : null

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "route53-zones"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
