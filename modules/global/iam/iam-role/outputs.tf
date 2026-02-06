# =============================================================================
# IAM Role Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "IAM role ID"
  value       = aws_iam_role.this.id
}

output "arn" {
  description = "IAM role ARN"
  value       = aws_iam_role.this.arn
}

output "name" {
  description = "IAM role name"
  value       = aws_iam_role.this.name
}

# -----------------------------------------------------------------------------
# Role Details
# -----------------------------------------------------------------------------

output "unique_id" {
  description = "IAM role unique ID"
  value       = aws_iam_role.this.unique_id
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this IAM role"
  value = {
    tier                  = var.tier
    max_session_duration  = local.max_session_duration
    force_detach_policies = local.force_detach_policies
    path                  = var.path
    permissions_boundary  = var.permissions_boundary_arn
    managed_policies      = length(var.managed_policy_arns)
    inline_policies       = length(var.inline_policies)
  }
}
