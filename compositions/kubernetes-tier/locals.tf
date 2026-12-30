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
  # EBS CSI Driver Role
  # ---------------------------------------------------------------------------
  # Decided from inputs only, so the addon list is known before the role exists.
  create_ebs_csi_role = local.enabled && local.enable_addons && var.ebs_csi_irsa

  addon_role_arns = local.create_ebs_csi_role ? {
    aws-ebs-csi-driver = module.ebs_csi_irsa[0].arn
  } : {}

  # The role created here replaces one set on the driver in var.addons.
  addons = var.addons == null ? null : {
    for name, addon in var.addons : name => merge(addon, {
      service_account_role_arn = local.create_ebs_csi_role && name == "aws-ebs-csi-driver" ? null : addon.service_account_role_arn
    })
  }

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
