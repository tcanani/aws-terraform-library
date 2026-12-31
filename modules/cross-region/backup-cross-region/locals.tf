# =============================================================================
# Backup Cross-Region Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled                             = false
      destination_delete_after_days       = 1
      destination_cold_storage_after_days = null
    }
    starter = {
      enabled                             = false
      destination_delete_after_days       = 7
      destination_cold_storage_after_days = null
    }
    standard = {
      enabled                             = false
      destination_delete_after_days       = 30
      destination_cold_storage_after_days = null
    }
    enterprise = {
      enabled                             = true
      destination_delete_after_days       = 90
      destination_cold_storage_after_days = null
    }
  }

  defaults = {
    enabled                             = true
    destination_delete_after_days       = 7
    destination_cold_storage_after_days = null
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  destination_delete_after_days       = var.destination_delete_after_days != null ? var.destination_delete_after_days : local.tier_config.destination_delete_after_days
  destination_cold_storage_after_days = var.destination_cold_storage_after_days != null ? var.destination_cold_storage_after_days : local.tier_config.destination_cold_storage_after_days

  # Destination vault ARN resolution
  dest_vault_arn = var.create_destination_vault ? aws_backup_vault.destination[0].arn : var.destination_vault_arn

  # IAM role ARN resolution
  backup_role_arn = var.create_iam_role ? aws_iam_role.backup[0].arn : var.iam_role_arn

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix            = "${var.name}-${var.environment}"
  destination_vault_name = coalesce(var.destination_vault_name, "${local.name_prefix}-backup-vault-replica")

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "backup-cross-region"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
