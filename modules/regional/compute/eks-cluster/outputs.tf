# =============================================================================
# EKS Cluster Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "EKS cluster ID"
  value       = local.enabled ? aws_eks_cluster.this[0].id : ""
}

output "arn" {
  description = "EKS cluster ARN"
  value       = local.enabled ? aws_eks_cluster.this[0].arn : ""
}

output "name" {
  description = "EKS cluster name"
  value       = local.enabled ? aws_eks_cluster.this[0].name : ""
}

# -----------------------------------------------------------------------------
# Cluster Details
# -----------------------------------------------------------------------------

output "endpoint" {
  description = "EKS cluster API server endpoint"
  value       = local.enabled ? aws_eks_cluster.this[0].endpoint : ""
}

output "certificate_authority" {
  description = "Base64 encoded certificate authority data for the cluster"
  value       = local.enabled ? aws_eks_cluster.this[0].certificate_authority[0].data : ""
}

output "cluster_security_group_id" {
  description = "EKS cluster-managed security group ID"
  value       = local.enabled ? aws_eks_cluster.this[0].vpc_config[0].cluster_security_group_id : ""
}

# -----------------------------------------------------------------------------
# OIDC Provider
# -----------------------------------------------------------------------------

output "oidc_provider_arn" {
  description = "ARN of the OIDC provider for IRSA"
  value       = local.enabled && local.enable_oidc ? aws_iam_openid_connect_provider.this[0].arn : ""
}

output "oidc_provider_url" {
  description = "OIDC issuer URL without the https:// prefix"
  value       = local.enabled && local.enable_oidc ? replace(aws_eks_cluster.this[0].identity[0].oidc[0].issuer, "https://", "") : ""
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this EKS cluster"
  value = {
    tier                      = var.tier
    enabled                   = local.enabled
    kubernetes_version        = var.kubernetes_version
    endpoint_public_access    = local.endpoint_public_access
    endpoint_private_access   = local.endpoint_private_access
    enabled_cluster_log_types = local.enabled_cluster_log_types
    enable_secrets_encryption = local.enable_secrets_encryption
    enable_oidc               = local.enable_oidc
    public_access_cidrs       = local.endpoint_public_access ? var.public_access_cidrs : []
    support_type              = var.support_type
    authentication_mode       = var.authentication_mode

    bootstrap_cluster_creator_admin_permissions = var.bootstrap_cluster_creator_admin_permissions

    access_entries = keys(var.access_entries)
  }
}
