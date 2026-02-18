# =============================================================================
# Kubernetes Tier Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled              = false
      node_group_count     = 0
      enable_fargate       = false
      enable_addons        = false
      enable_vpc_endpoints = false
    }
    starter = {
      enabled              = true
      node_group_count     = 1
      enable_fargate       = false
      enable_addons        = true
      enable_vpc_endpoints = false
    }
    standard = {
      enabled              = true
      node_group_count     = 1
      enable_fargate       = false
      enable_addons        = true
      enable_vpc_endpoints = true
    }
    enterprise = {
      enabled              = true
      node_group_count     = 1
      enable_fargate       = true
      enable_addons        = true
      enable_vpc_endpoints = true
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enabled              = coalesce(var.enabled, local.tier_config.enabled)
  node_group_count     = coalesce(var.node_group_count, local.tier_config.node_group_count)
  enable_fargate       = coalesce(var.enable_fargate, local.tier_config.enable_fargate)
  enable_addons        = coalesce(var.enable_addons, local.tier_config.enable_addons)
  enable_vpc_endpoints = coalesce(var.enable_vpc_endpoints, local.tier_config.enable_vpc_endpoints)

  endpoint_subnet_ids = coalesce(var.endpoint_subnet_ids, var.subnet_ids)

  # ---------------------------------------------------------------------------
  # IRSA Addon Merging
  # ---------------------------------------------------------------------------
  # When IRSA is created for ebs-csi-driver, merge the role ARN into addons
  ebs_csi_irsa_arn = local.enabled && local.enable_addons && var.ebs_csi_irsa ? module.ebs_csi_irsa[0].arn : null

  addons_with_irsa = local.ebs_csi_irsa_arn != null && var.addons != null ? merge(
    var.addons,
    contains(keys(var.addons), "aws-ebs-csi-driver") ? {
      aws-ebs-csi-driver = merge(var.addons["aws-ebs-csi-driver"], {
        service_account_role_arn = local.ebs_csi_irsa_arn
      })
    } : {}
  ) : var.addons

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "kubernetes-tier"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
