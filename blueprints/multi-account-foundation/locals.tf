# =============================================================================
# Multi-Account Foundation Blueprint - Locals
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Blueprint   = "multi-account-foundation"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # ---------------------------------------------------------------------------
  # Organization Admin Settings
  # ---------------------------------------------------------------------------
  is_org_admin = var.guardduty_admin_account_id != null
  is_org_trail = true # Always org trail in multi-account
}
