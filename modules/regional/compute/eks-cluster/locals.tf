# =============================================================================
# EKS Cluster Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      enabled                   = false
      endpoint_public_access    = true
      endpoint_private_access   = false
      enabled_cluster_log_types = []
      enable_secrets_encryption = false
      enable_oidc               = false
    }
    starter = {
      enabled                   = true
      endpoint_public_access    = true
      endpoint_private_access   = false
      enabled_cluster_log_types = ["api", "audit"]
      enable_secrets_encryption = false
      enable_oidc               = true
    }
    standard = {
      enabled                   = true
      endpoint_public_access    = true
      endpoint_private_access   = true
      enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
      enable_secrets_encryption = true
      enable_oidc               = true
    }
    enterprise = {
      enabled                   = true
      endpoint_public_access    = false
      endpoint_private_access   = true
      enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
      enable_secrets_encryption = true
      enable_oidc               = true
    }
  }

  defaults = {
    enabled                   = true
    endpoint_public_access    = true
    endpoint_private_access   = false
    enabled_cluster_log_types = ["api", "audit"]
    enable_secrets_encryption = false
    enable_oidc               = true
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enabled                   = coalesce(var.enabled, local.tier_config.enabled)
  endpoint_public_access    = coalesce(var.endpoint_public_access, local.tier_config.endpoint_public_access)
  endpoint_private_access   = coalesce(var.endpoint_private_access, local.tier_config.endpoint_private_access)
  enabled_cluster_log_types = coalesce(var.enabled_cluster_log_types, local.tier_config.enabled_cluster_log_types)
  enable_secrets_encryption = coalesce(var.enable_secrets_encryption, local.tier_config.enable_secrets_encryption)
  enable_oidc               = coalesce(var.enable_oidc, local.tier_config.enable_oidc)

  # ---------------------------------------------------------------------------
  # Access Policies (one item per entry and policy)
  # ---------------------------------------------------------------------------
  access_policy_associations = merge([
    for entry_key, entry in var.access_entries : {
      for policy_key, policy in entry.policy_associations :
      "${entry_key}/${policy_key}" => merge(policy, { entry_key = entry_key })
    }
  ]...)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix    = "${var.name}-${var.environment}"
  cluster_name   = "${local.name_prefix}-eks"
  log_group_name = "/aws/eks/${local.cluster_name}/cluster" # the name EKS writes to

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "eks-cluster"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
