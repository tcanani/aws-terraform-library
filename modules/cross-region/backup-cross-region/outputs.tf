# =============================================================================
# Backup Cross-Region Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Backup plan ID"
  value       = aws_backup_plan.this.id
}

output "arn" {
  description = "Backup plan ARN"
  value       = aws_backup_plan.this.arn
}

output "name" {
  description = "Backup plan name"
  value       = aws_backup_plan.this.name
}

# -----------------------------------------------------------------------------
# Destination Vault
# -----------------------------------------------------------------------------

output "destination_vault_arn" {
  description = "ARN of the destination backup vault"
  value       = local.dest_vault_arn
}

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

output "iam_role_arn" {
  description = "ARN of the IAM role used for backup operations"
  value       = local.backup_role_arn
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this cross-region backup"
  value = {
    tier                                = var.tier
    schedule                            = var.schedule
    source_delete_after_days            = var.source_delete_after_days
    destination_delete_after_days       = local.destination_delete_after_days
    destination_cold_storage_after_days = local.destination_cold_storage_after_days
  }
}
