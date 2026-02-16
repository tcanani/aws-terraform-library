# =============================================================================
# Kubernetes Tier Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# EKS Cluster
# -----------------------------------------------------------------------------

output "cluster_id" {
  description = "EKS cluster ID"
  value       = local.enabled ? module.eks_cluster[0].id : null
}

output "cluster_arn" {
  description = "EKS cluster ARN"
  value       = local.enabled ? module.eks_cluster[0].arn : null
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = local.enabled ? module.eks_cluster[0].name : null
}

output "cluster_endpoint" {
  description = "EKS cluster API server endpoint"
  value       = local.enabled ? module.eks_cluster[0].endpoint : null
}

output "cluster_certificate_authority" {
  description = "Base64 encoded certificate authority data for the cluster"
  value       = local.enabled ? module.eks_cluster[0].certificate_authority : null
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC provider for IRSA"
  value       = local.enabled ? module.eks_cluster[0].oidc_provider_arn : null
}

# -----------------------------------------------------------------------------
# Node Group
# -----------------------------------------------------------------------------

output "node_group_arn" {
  description = "EKS node group ARN"
  value       = local.enabled && local.node_group_count > 0 ? module.node_group[0].arn : null
}

output "node_group_name" {
  description = "EKS node group name"
  value       = local.enabled && local.node_group_count > 0 ? module.node_group[0].name : null
}

# -----------------------------------------------------------------------------
# Fargate Profile
# -----------------------------------------------------------------------------

output "fargate_profile_arn" {
  description = "EKS Fargate profile ARN"
  value       = local.enabled && local.enable_fargate ? module.fargate_profile[0].arn : null
}

# -----------------------------------------------------------------------------
# VPC Endpoints
# -----------------------------------------------------------------------------

output "vpc_endpoint_ids" {
  description = "VPC endpoint configuration"
  value       = local.enabled && local.enable_vpc_endpoints ? module.vpc_endpoints[0].config : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this kubernetes tier"
  value = {
    tier                 = var.tier
    enabled              = local.enabled
    node_group_count     = local.node_group_count
    enable_fargate       = local.enable_fargate
    enable_addons        = local.enable_addons
    enable_vpc_endpoints = local.enable_vpc_endpoints
    ebs_csi_irsa         = var.ebs_csi_irsa
    kubernetes_version   = var.kubernetes_version
  }
}
