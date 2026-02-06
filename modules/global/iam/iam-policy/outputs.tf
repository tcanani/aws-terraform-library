# =============================================================================
# IAM Policy Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "IAM policy ID"
  value       = aws_iam_policy.this.id
}

output "arn" {
  description = "IAM policy ARN"
  value       = aws_iam_policy.this.arn
}

output "name" {
  description = "IAM policy name"
  value       = aws_iam_policy.this.name
}

# -----------------------------------------------------------------------------
# Policy Details
# -----------------------------------------------------------------------------

output "policy_id" {
  description = "IAM policy unique ID"
  value       = aws_iam_policy.this.policy_id
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this IAM policy"
  value = {
    tier = var.tier
    path = local.path
  }
}
