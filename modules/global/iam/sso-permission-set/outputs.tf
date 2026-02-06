# =============================================================================
# SSO Permission Set Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Permission set ID"
  value       = aws_ssoadmin_permission_set.this.id
}

output "arn" {
  description = "Permission set ARN"
  value       = aws_ssoadmin_permission_set.this.arn
}

output "name" {
  description = "Permission set name"
  value       = aws_ssoadmin_permission_set.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this SSO permission set"
  value = {
    instance_arn     = var.instance_arn
    session_duration = local.session_duration
    created_date     = aws_ssoadmin_permission_set.this.created_date
    tier             = var.tier
  }
}
