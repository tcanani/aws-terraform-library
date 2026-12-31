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

  precondition {
    condition     = !local.enabled || (module.eks_cluster[0].config.endpoint_public_access || module.eks_cluster[0].config.endpoint_private_access)
    error_message = "The cluster needs a public or a private API endpoint."
  }

  precondition {
    condition     = !local.enabled || (module.eks_cluster[0].config.endpoint_private_access || !module.eks_cluster[0].config.endpoint_public_access || try(contains(var.public_access_cidrs, "0.0.0.0/0"), false))
    error_message = "Limiting public_access_cidrs cuts the nodes off from the API unless endpoint_private_access is true."
  }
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

    cluster                   = local.enabled ? module.eks_cluster[0].config : null
    require_imdsv2            = local.enabled && local.node_group_count > 0 ? module.node_group[0].config.require_imdsv2 : false
    imds_hop_limit            = local.enabled && local.node_group_count > 0 ? module.node_group[0].config.imds_hop_limit : null
    addon_role_arns           = local.enabled && local.enable_addons ? module.addons[0].config.service_account_role_arns : {}
    gateway_route_table_ids   = local.enabled && local.enable_vpc_endpoints ? module.vpc_endpoints[0].config.gateway_route_table_ids : []
    enable_network_policy     = local.enabled && local.enable_addons ? module.addons[0].config.enable_network_policy : false
    enable_pod_identity_agent = local.enabled && local.enable_addons ? module.addons[0].config.enable_pod_identity_agent : false
    interface_endpoints       = local.enabled && local.enable_vpc_endpoints ? keys(module.vpc_endpoints[0].config.interface_endpoint_ids) : []
  }
}
