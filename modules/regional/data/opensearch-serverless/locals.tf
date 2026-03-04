# =============================================================================
# OpenSearch Serverless Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      standby_replicas    = "DISABLED"
      network_policy_type = "public"
      encryption          = "aws_owned_key"
    }
    starter = {
      standby_replicas    = "ENABLED"
      network_policy_type = "public"
      encryption          = "aws_owned_key"
    }
    standard = {
      standby_replicas    = "ENABLED"
      network_policy_type = "vpc"
      encryption          = "customer_kms"
    }
    enterprise = {
      standby_replicas    = "ENABLED"
      network_policy_type = "vpc"
      encryption          = "customer_kms"
    }
  }

  defaults = {
    standby_replicas    = "ENABLED"
    network_policy_type = "public"
    encryption          = "aws_owned_key"
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  standby_replicas    = coalesce(var.standby_replicas, local.tier_config.standby_replicas)
  network_policy_type = coalesce(var.network_policy_type, local.tier_config.network_policy_type)
  encryption          = var.kms_key_arn != null ? "customer_kms" : local.tier_config.encryption

  # Derived settings
  use_customer_kms = local.encryption == "customer_kms" && var.kms_key_arn != null
  kms_key_arn      = local.use_customer_kms ? var.kms_key_arn : null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  # Collection names must be lowercase, 3-32 chars, alphanumeric and hyphens only
  name_prefix     = "${var.name}-${var.environment}"
  collection_name = lower(replace(local.name_prefix, "_", "-"))

  description = coalesce(
    var.description,
    "OpenSearch Serverless collection for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "opensearch-serverless"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
