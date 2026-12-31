# =============================================================================
# Backup Plan Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      schedule                 = "cron(0 5 * * ? *)"
      delete_after_days        = 1
      cold_storage_after_days  = null
      enable_continuous_backup = false
    }
    starter = {
      schedule                 = "cron(0 5 * * ? *)"
      delete_after_days        = 7
      cold_storage_after_days  = null
      enable_continuous_backup = false
    }
    standard = {
      schedule                 = "cron(0 5 * * ? *)"
      delete_after_days        = 30
      cold_storage_after_days  = null
      enable_continuous_backup = false
    }
    enterprise = {
      schedule                 = "cron(0 0/4 * * ? *)"
      delete_after_days        = 90
      cold_storage_after_days  = null
      enable_continuous_backup = true
    }
  }

  defaults = {
    schedule                 = "cron(0 5 * * ? *)"
    delete_after_days        = 7
    cold_storage_after_days  = null
    enable_continuous_backup = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  schedule                 = coalesce(var.schedule, local.tier_config.schedule)
  delete_after_days        = var.delete_after_days != null ? var.delete_after_days : local.tier_config.delete_after_days
  cold_storage_after_days  = var.cold_storage_after_days != null ? var.cold_storage_after_days : local.tier_config.cold_storage_after_days
  enable_continuous_backup = coalesce(var.enable_continuous_backup, local.tier_config.enable_continuous_backup)

  # Continuous backups are kept for at most 35 days and never move to cold
  # storage. When the plan asks for more than that, point-in-time recovery gets
  # its own rule and the scheduled snapshots keep the requested lifecycle.
  continuous_max_days      = 35
  separate_continuous_rule = local.enable_continuous_backup && (local.delete_after_days > local.continuous_max_days || local.cold_storage_after_days != null)

  # IAM role ARN resolution
  backup_role_arn = var.create_iam_role ? aws_iam_role.backup[0].arn : var.iam_role_arn

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "backup-plan"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
