# =============================================================================
# AWS Organizations Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      aws_service_access_principals = [
        "cloudtrail.amazonaws.com",
      ]
      enabled_policy_types = ["SERVICE_CONTROL_POLICY"]
      deny_root_access     = false
      organizational_units = {
        workloads = { parent_name = null }
      }
    }
    starter = {
      aws_service_access_principals = [
        "cloudtrail.amazonaws.com",
        "guardduty.amazonaws.com",
      ]
      enabled_policy_types = ["SERVICE_CONTROL_POLICY"]
      deny_root_access     = false
      organizational_units = {
        workloads = { parent_name = null }
      }
    }
    standard = {
      aws_service_access_principals = [
        "cloudtrail.amazonaws.com",
        "config.amazonaws.com",
        "guardduty.amazonaws.com",
        "securityhub.amazonaws.com",
        "sso.amazonaws.com",
      ]
      enabled_policy_types = ["SERVICE_CONTROL_POLICY", "TAG_POLICY"]
      deny_root_access     = true
      organizational_units = {
        security  = { parent_name = null }
        shared    = { parent_name = null }
        workloads = { parent_name = null }
      }
    }
    enterprise = {
      aws_service_access_principals = [
        "backup.amazonaws.com",
        "cloudtrail.amazonaws.com",
        "config.amazonaws.com",
        "guardduty.amazonaws.com",
        "ram.amazonaws.com",
        "securityhub.amazonaws.com",
        "sso.amazonaws.com",
        "tagpolicies.tag.amazonaws.com",
      ]
      enabled_policy_types = ["SERVICE_CONTROL_POLICY", "TAG_POLICY", "BACKUP_POLICY"]
      deny_root_access     = true
      organizational_units = {
        security  = { parent_name = null }
        shared    = { parent_name = null }
        workloads = { parent_name = null }
        sandbox   = { parent_name = null }
        suspended = { parent_name = null }
      }
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  aws_service_access_principals = coalesce(var.aws_service_access_principals, local.tier_config.aws_service_access_principals)
  enabled_policy_types          = coalesce(var.enabled_policy_types, local.tier_config.enabled_policy_types)
  deny_root_access              = coalesce(var.create_deny_root_access_scp, local.tier_config.deny_root_access)
  organizational_units          = var.organizational_units != null ? var.organizational_units : local.tier_config.organizational_units

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "organization"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
