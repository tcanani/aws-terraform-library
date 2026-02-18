# =============================================================================
# Backup Cross-Account Module - Locals (Tier Resolution)
# =============================================================================

data "aws_caller_identity" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled                       = false
      destination_delete_after_days = 1
    }
    starter = {
      enabled                       = false
      destination_delete_after_days = 7
    }
    standard = {
      enabled                       = false
      destination_delete_after_days = 30
    }
    enterprise = {
      enabled                       = true
      destination_delete_after_days = 90
    }
  }

  defaults = {
    enabled                       = true
    destination_delete_after_days = 7
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  destination_delete_after_days = var.destination_delete_after_days != null ? var.destination_delete_after_days : local.tier_config.destination_delete_after_days

  # Current account ID
  current_account_id = data.aws_caller_identity.current.account_id

  # All account IDs allowed to copy to the destination vault
  all_allowed_account_ids = distinct(concat([var.source_account_id], var.destination_account_ids))

  # Destination vault ARN resolution
  dest_vault_arn = var.create_destination_vault ? aws_backup_vault.destination[0].arn : var.destination_vault_arn

  # IAM role ARN resolution
  backup_role_arn = var.create_iam_role ? aws_iam_role.backup[0].arn : var.iam_role_arn

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix            = "${var.name}-${var.environment}"
  destination_vault_name = coalesce(var.destination_vault_name, "${local.name_prefix}-backup-vault-cross-account")

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "backup-cross-account"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
