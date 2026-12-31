# =============================================================================
# EKS Addons Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      addons = {}
    }
    starter = {
      addons = {
        vpc-cni = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        coredns = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        kube-proxy = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
      }
    }
    standard = {
      addons = {
        vpc-cni = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        coredns = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        kube-proxy = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        aws-ebs-csi-driver = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
      }
    }
    enterprise = {
      addons = {
        vpc-cni = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        coredns = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        kube-proxy = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
        aws-ebs-csi-driver = {
          resolve_conflicts_on_create = "OVERWRITE"
          resolve_conflicts_on_update = "OVERWRITE"
          addon_version               = null
          service_account_role_arn    = null
          configuration_values        = null
        }
      }
    }
  }

  defaults = {
    addons = {
      vpc-cni = {
        resolve_conflicts_on_create = "OVERWRITE"
        resolve_conflicts_on_update = "OVERWRITE"
        addon_version               = null
        service_account_role_arn    = null
        configuration_values        = null
      }
      coredns = {
        resolve_conflicts_on_create = "OVERWRITE"
        resolve_conflicts_on_update = "OVERWRITE"
        addon_version               = null
        service_account_role_arn    = null
        configuration_values        = null
      }
      kube-proxy = {
        resolve_conflicts_on_create = "OVERWRITE"
        resolve_conflicts_on_update = "OVERWRITE"
        addon_version               = null
        service_account_role_arn    = null
        configuration_values        = null
      }
    }
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  base_addons = var.addons != null ? var.addons : local.tier_config.addons

  # The caller's own entry wins, so a pinned agent version is kept.
  requested_addons = merge(
    var.enable_pod_identity_agent ? {
      eks-pod-identity-agent = {
        resolve_conflicts_on_create = "OVERWRITE"
        resolve_conflicts_on_update = "OVERWRITE"
        addon_version               = null
        service_account_role_arn    = null
        configuration_values        = null
      }
    } : {},
    local.base_addons
  )

  # Addon settings may be JSON or YAML; yamldecode reads both.
  network_policy_configuration = var.enable_network_policy ? {
    vpc-cni = jsonencode(merge(
      yamldecode(coalesce(try(local.base_addons["vpc-cni"].configuration_values, null), "{}")),
      { enableNetworkPolicy = "true" }
    ))
  } : {}

  addons = {
    for name, addon in local.requested_addons : name => merge(addon, {
      service_account_role_arn = try(coalesce(addon.service_account_role_arn, lookup(var.service_account_role_arns, name, null)), null)

      configuration_values = lookup(local.network_policy_configuration, name, addon.configuration_values)
    })
  }

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "eks-addons"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
