# =============================================================================
# Network Stack Composition - Locals (Tier Resolution)
# =============================================================================

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      az_count     = 2
      nat_strategy = "none"
    }
    starter = {
      az_count     = 2
      nat_strategy = "single"
    }
    standard = {
      az_count     = 3
      nat_strategy = "ha"
    }
    enterprise = {
      az_count     = 3
      nat_strategy = "per_az"
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  az_count     = var.availability_zones != null ? length(var.availability_zones) : local.tier_config.az_count
  nat_strategy = coalesce(var.nat_strategy, local.tier_config.nat_strategy)

  # Get AZs - use provided or auto-select based on count
  availability_zones = var.availability_zones != null ? var.availability_zones : slice(
    data.aws_availability_zones.available.names,
    0,
    min(local.az_count, length(data.aws_availability_zones.available.names))
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "network-stack"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
