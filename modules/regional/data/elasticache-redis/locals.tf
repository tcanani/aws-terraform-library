# =============================================================================
# ElastiCache Redis Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      node_type                  = "cache.t3.micro"
      num_cache_nodes            = 1
      cluster_mode_enabled       = false
      num_node_groups            = 1
      replicas_per_node_group    = 0
      multi_az_enabled           = false
      automatic_failover_enabled = false
      snapshot_retention_limit   = 0
    }
    starter = {
      node_type                  = "cache.t3.micro"
      num_cache_nodes            = 1
      cluster_mode_enabled       = false
      num_node_groups            = 1
      replicas_per_node_group    = 0
      multi_az_enabled           = false
      automatic_failover_enabled = false
      snapshot_retention_limit   = 1
    }
    standard = {
      node_type                  = "cache.t3.small"
      num_cache_nodes            = 2
      cluster_mode_enabled       = false
      num_node_groups            = 1
      replicas_per_node_group    = 1
      multi_az_enabled           = true
      automatic_failover_enabled = true
      snapshot_retention_limit   = 7
    }
    enterprise = {
      node_type                  = "cache.r6g.large"
      num_cache_nodes            = 2
      cluster_mode_enabled       = true
      num_node_groups            = 2
      replicas_per_node_group    = 1
      multi_az_enabled           = true
      automatic_failover_enabled = true
      snapshot_retention_limit   = 14
    }
  }

  defaults = {
    node_type                  = "cache.t3.micro"
    num_cache_nodes            = 1
    cluster_mode_enabled       = false
    num_node_groups            = 1
    replicas_per_node_group    = 0
    multi_az_enabled           = false
    automatic_failover_enabled = false
    snapshot_retention_limit   = 1
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  engine_version         = coalesce(var.engine_version, var.engine == "valkey" ? "8.2" : "7.1")
  engine_major           = split(".", local.engine_version)[0]
  parameter_group_family = coalesce(var.parameter_group_family, var.engine == "redis" && local.engine_major == "6" ? "redis6.x" : "${var.engine}${local.engine_major}")

  node_type                = coalesce(var.node_type, local.tier_config.node_type)
  num_cache_nodes          = coalesce(var.num_cache_nodes, local.tier_config.num_cache_nodes)
  cluster_mode_enabled     = coalesce(var.cluster_mode_enabled, local.tier_config.cluster_mode_enabled)
  num_node_groups          = coalesce(var.num_node_groups, local.tier_config.num_node_groups)
  replicas_per_node_group  = coalesce(var.replicas_per_node_group, local.tier_config.replicas_per_node_group)
  multi_az_enabled         = coalesce(var.multi_az_enabled, local.tier_config.multi_az_enabled)
  snapshot_retention_limit = coalesce(var.snapshot_retention_limit, local.tier_config.snapshot_retention_limit)

  # TLS clients need the rediss scheme
  url_scheme = var.transit_encryption_enabled ? "rediss" : "redis"

  # Automatic failover requires at least 2 nodes
  automatic_failover_enabled = coalesce(
    var.automatic_failover_enabled,
    local.tier_config.automatic_failover_enabled
  ) && (local.cluster_mode_enabled || local.num_cache_nodes > 1)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix       = "${var.name}-${var.environment}"
  replication_group = "${local.name_prefix}-redis"
  subnet_group_name = "${local.name_prefix}-redis-subnet"
  parameter_group   = "${local.name_prefix}-redis-params"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "elasticache-redis"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
