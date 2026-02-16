# =============================================================================
# EKS Fargate Profile Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "EKS Fargate profile ID"
  value       = local.enabled ? aws_eks_fargate_profile.this[0].id : ""
}

output "arn" {
  description = "EKS Fargate profile ARN"
  value       = local.enabled ? aws_eks_fargate_profile.this[0].arn : ""
}

output "name" {
  description = "EKS Fargate profile name"
  value       = local.enabled ? aws_eks_fargate_profile.this[0].fargate_profile_name : ""
}

# -----------------------------------------------------------------------------
# Additional Outputs
# -----------------------------------------------------------------------------

output "role_arn" {
  description = "IAM role ARN for the Fargate pod execution role"
  value       = local.enabled ? aws_iam_role.fargate[0].arn : ""
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this EKS Fargate profile"
  value = {
    enabled      = local.enabled
    profile_name = local.profile_name
    selectors    = var.selectors
    role_arn     = local.enabled ? aws_iam_role.fargate[0].arn : ""
  }
}
