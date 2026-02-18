# =============================================================================
# Data Tier Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      database_serverless          = true
      database_instance_count      = 1
      database_deletion_protection = false
      cache_cluster_mode           = false
    }
    starter = {
      database_serverless          = true
      database_instance_count      = 1
      database_deletion_protection = false
      cache_cluster_mode           = false
    }
    standard = {
      database_serverless          = true
      database_instance_count      = 2
      database_deletion_protection = false
      cache_cluster_mode           = false
    }
    enterprise = {
      database_serverless          = false
      database_instance_count      = 3
      database_deletion_protection = true
      cache_cluster_mode           = true
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  database_serverless          = coalesce(var.database_serverless, local.tier_config.database_serverless)
  database_instance_count      = coalesce(var.database_instance_count, local.tier_config.database_instance_count)
  database_deletion_protection = coalesce(var.database_deletion_protection, local.tier_config.database_deletion_protection)
  cache_cluster_mode           = coalesce(var.cache_cluster_mode, local.tier_config.cache_cluster_mode)

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "data-tier"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
