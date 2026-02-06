# =============================================================================
# Backup Vault Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Backup Vault
# -----------------------------------------------------------------------------

resource "aws_backup_vault" "this" {
  name        = local.vault_name
  kms_key_arn = local.effective_kms_key_arn

  tags = merge(local.tags, {
    Name = local.vault_name
  })
}

# -----------------------------------------------------------------------------
# Vault Lock Configuration
# -----------------------------------------------------------------------------

resource "aws_backup_vault_lock_configuration" "this" {
  count = local.enable_vault_lock ? 1 : 0

  backup_vault_name   = aws_backup_vault.this.name
  min_retention_days  = local.min_retention_days
  max_retention_days  = local.max_retention_days
  changeable_for_days = local.changeable_for_days
}

# -----------------------------------------------------------------------------
# Vault Access Policy
# -----------------------------------------------------------------------------

resource "aws_backup_vault_policy" "this" {
  count = var.access_policy != null ? 1 : 0

  backup_vault_name = aws_backup_vault.this.name
  policy            = var.access_policy
}

# -----------------------------------------------------------------------------
# Vault Notifications
# -----------------------------------------------------------------------------

resource "aws_backup_vault_notifications" "this" {
  count = var.notification_sns_topic_arn != null ? 1 : 0

  backup_vault_name   = aws_backup_vault.this.name
  sns_topic_arn       = var.notification_sns_topic_arn
  backup_vault_events = var.notification_events
}
