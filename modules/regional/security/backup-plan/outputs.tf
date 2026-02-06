# =============================================================================
# Backup Plan Module - Outputs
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
# Selection Details
# -----------------------------------------------------------------------------

output "selection_ids" {
  description = "Map of backup selection names to their IDs"
  value       = { for k, v in aws_backup_selection.this : k => v.id }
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
  description = "Resolved configuration for this backup plan"
  value = {
    tier                      = var.tier
    schedule                  = local.schedule
    delete_after_days         = local.delete_after_days
    cold_storage_after_days   = local.cold_storage_after_days
    enable_continuous_backup  = local.enable_continuous_backup
    start_window_minutes      = var.start_window_minutes
    completion_window_minutes = var.completion_window_minutes
  }
}
