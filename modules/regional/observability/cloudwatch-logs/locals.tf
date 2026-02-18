# =============================================================================
# CloudWatch Logs Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      retention_in_days = 1
    }
    starter = {
      retention_in_days = 7
    }
    standard = {
      retention_in_days = 30
    }
    enterprise = {
      retention_in_days = 90
    }
  }

  defaults = {
    retention_in_days = 14
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  retention_in_days = coalesce(var.retention_in_days, local.tier_config.retention_in_days)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "/${var.name}/${var.environment}"

  # ---------------------------------------------------------------------------
  # Log Groups with resolved configuration
  # ---------------------------------------------------------------------------
  log_groups = {
    for key, config in var.log_groups : key => {
      name              = config.name_suffix != null ? "${local.name_prefix}/${config.name_suffix}" : "${local.name_prefix}/${key}"
      retention_in_days = coalesce(config.retention_in_days, local.retention_in_days)
      kms_key_id        = try(coalesce(config.kms_key_id, var.kms_key_id), null)
      skip_destroy      = config.skip_destroy
      tags              = config.tags
    }
  }

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "cloudwatch-logs"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
