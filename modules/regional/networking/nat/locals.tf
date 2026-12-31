# =============================================================================
# NAT Gateway Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      strategy = "none"
    }
    starter = {
      strategy = "single"
    }
    standard = {
      strategy = "ha"
    }
    enterprise = {
      strategy = "per_az"
    }
  }

  # Default values when no tier is specified
  defaults = {
    strategy = "single"
  }

  # Get tier config or defaults
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration (variable override > tier default)
  # ---------------------------------------------------------------------------
  strategy = coalesce(var.strategy, local.tier_config.strategy)

  # ---------------------------------------------------------------------------
  # NAT Gateway Count Calculation
  # ---------------------------------------------------------------------------
  az_count = length(var.public_subnet_ids)

  nat_count = var.enabled ? (
    local.strategy == "none" ? 0 :
    local.strategy == "single" ? 1 :
    local.strategy == "ha" ? min(2, local.az_count) :
    local.az_count # per_az
  ) : 0

  # ---------------------------------------------------------------------------
  # Route Table Mapping
  # ---------------------------------------------------------------------------
  # Map each private route table to its NAT Gateway index
  # For single: all route tables use NAT 0
  # For ha: distribute route tables across 2 NATs
  # For per_az: each route table gets its own NAT (1:1)

  private_rt_to_nat = {
    for i, rt_id in var.private_route_table_ids :
    tostring(i) => {
      route_table_id = rt_id
      nat_index = (
        local.strategy == "single" ? 0 :
        local.strategy == "ha" ? i % max(1, local.nat_count) :
        i % max(1, local.nat_count) # per_az: 1:1 mapping
      )
    }
  }

  data_rt_to_nat = var.enable_data_subnet_nat ? {
    for i, rt_id in var.data_route_table_ids :
    tostring(i) => {
      route_table_id = rt_id
      nat_index = (
        local.strategy == "single" ? 0 :
        local.strategy == "ha" ? i % max(1, local.nat_count) :
        i % max(1, local.nat_count) # per_az: 1:1 mapping
      )
    }
  } : {}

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
    Module      = "nat"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
