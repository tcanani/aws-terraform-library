# =============================================================================
# EKS Pod Identity Module - Outputs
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
# Pod Identity Association
# -----------------------------------------------------------------------------

output "association_id" {
  description = "Pod Identity association ID"
  value       = aws_eks_pod_identity_association.this.association_id
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this Pod Identity role"
  value = {
    role_name                 = local.role_name
    tier                      = var.tier
    cluster_name              = local.cluster_name
    service_account_name      = var.service_account_name
    service_account_namespace = var.service_account_namespace
    permissions_boundary      = var.permissions_boundary_arn
    managed_policies          = length(var.managed_policy_arns)
    inline_policies           = length(var.inline_policies)
  }
}
