# =============================================================================
# ElastiCache Redis Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Auth Token (generated if transit encryption enabled and not provided)
# -----------------------------------------------------------------------------

resource "random_password" "auth_token" {
  count = var.transit_encryption_enabled && var.auth_token == null ? 1 : 0

  length           = 32
  special          = true
  override_special = "!&#$^<>-"
}

locals {
  auth_token = var.transit_encryption_enabled ? coalesce(var.auth_token, random_password.auth_token[0].result) : null
}

# -----------------------------------------------------------------------------
# Subnet Group
# -----------------------------------------------------------------------------

resource "aws_elasticache_subnet_group" "this" {
  name       = local.subnet_group_name
  subnet_ids = var.subnet_ids

  tags = merge(local.tags, {
    Name = local.subnet_group_name
  })
}

# -----------------------------------------------------------------------------
# Parameter Group
# -----------------------------------------------------------------------------

resource "aws_elasticache_parameter_group" "this" {
  name   = local.parameter_group
  family = local.parameter_group_family

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  # Enable cluster mode if configured
  dynamic "parameter" {
    for_each = local.cluster_mode_enabled ? [1] : []
    content {
      name  = "cluster-enabled"
      value = "yes"
    }
  }

  tags = merge(local.tags, {
    Name = local.parameter_group
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Replication Group
# -----------------------------------------------------------------------------

resource "aws_elasticache_replication_group" "this" {
  replication_group_id = local.replication_group
  description          = "${title(var.engine)} cluster for ${var.name} (${var.environment})"

  # Engine
  engine               = var.engine
  engine_version       = local.engine_version
  port                 = var.port
  parameter_group_name = aws_elasticache_parameter_group.this.name

  # Node configuration
  node_type = local.node_type

  # For cluster mode disabled: use num_cache_clusters
  # For cluster mode enabled: use num_node_groups + replicas_per_node_group
  num_cache_clusters      = local.cluster_mode_enabled ? null : local.num_cache_nodes
  num_node_groups         = local.cluster_mode_enabled ? local.num_node_groups : null
  replicas_per_node_group = local.cluster_mode_enabled ? local.replicas_per_node_group : null

  # High Availability
  multi_az_enabled           = local.multi_az_enabled
  automatic_failover_enabled = local.automatic_failover_enabled

  # Network
  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = var.security_group_ids

  # Security
  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  kms_key_id                 = var.kms_key_id
  auth_token                 = local.auth_token

  # Backup
  snapshot_retention_limit  = local.snapshot_retention_limit
  snapshot_window           = var.snapshot_window
  final_snapshot_identifier = var.final_snapshot_identifier

  # Maintenance
  maintenance_window = var.maintenance_window

  # Updates
  apply_immediately          = false
  auto_minor_version_upgrade = true

  tags = merge(local.tags, {
    Name = local.replication_group
  })

  lifecycle {
    ignore_changes = [
      num_cache_clusters,
    ]
  }
}
