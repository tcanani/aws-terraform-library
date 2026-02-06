# =============================================================================
# Backup Vault Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Backup vault ID"
  value       = aws_backup_vault.this.id
}

output "arn" {
  description = "Backup vault ARN"
  value       = aws_backup_vault.this.arn
}

output "name" {
  description = "Backup vault name"
  value       = aws_backup_vault.this.name
}

# -----------------------------------------------------------------------------
# Vault Details
# -----------------------------------------------------------------------------

output "recovery_points" {
  description = "Number of recovery points in the vault"
  value       = aws_backup_vault.this.recovery_points
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this backup vault"
  value = {
    tier                = var.tier
    use_custom_kms      = local.use_custom_kms
    enable_vault_lock   = local.enable_vault_lock
    min_retention_days  = local.min_retention_days
    max_retention_days  = local.max_retention_days
    changeable_for_days = local.changeable_for_days
  }
}
