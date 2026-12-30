# =============================================================================
# EKS Addons Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Map of addon names to addon IDs"
  value       = { for k, v in aws_eks_addon.this : k => v.id }
}

output "arn" {
  description = "Map of addon names to addon ARNs"
  value       = { for k, v in aws_eks_addon.this : k => v.arn }
}

output "name" {
  description = "Comma-separated list of installed addon names"
  value       = join(", ", keys(aws_eks_addon.this))
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for EKS addons"
  value = {
    cluster_name       = var.cluster_name
    addon_count        = length(local.addons)
    addon_names        = keys(local.addons)
    kubernetes_version = var.kubernetes_version

    service_account_role_arns = { for name, addon in aws_eks_addon.this : name => addon.service_account_role_arn }
    enable_network_policy     = var.enable_network_policy
    enable_pod_identity_agent = var.enable_pod_identity_agent
  }
}
