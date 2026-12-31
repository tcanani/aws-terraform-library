# =============================================================================
# ElastiCache Global Datastore Module - Main
# =============================================================================
# Creates an ElastiCache Global Datastore for cross-region Redis replication.
#
# Usage pattern:
# 1. Create primary ElastiCache replication group using elasticache-redis module
# 2. Use this module to create the global datastore
# 3. Secondary replication group is created in the target region
# =============================================================================

# -----------------------------------------------------------------------------
# Global Replication Group
# -----------------------------------------------------------------------------

resource "aws_elasticache_global_replication_group" "this" {
  global_replication_group_id_suffix = var.suffix
  primary_replication_group_id       = var.primary_replication_group_id

  global_replication_group_description = "Global datastore for ${var.name}-${var.environment}"
}

# -----------------------------------------------------------------------------
# Secondary Replication Group
# -----------------------------------------------------------------------------

resource "aws_elasticache_replication_group" "secondary" {
  count  = var.create_secondary ? 1 : 0
  region = var.destination_region

  replication_group_id        = local.secondary_replication_id
  description                 = "Secondary replication group for ${var.name}-${var.environment}"
  global_replication_group_id = aws_elasticache_global_replication_group.this.global_replication_group_id

  subnet_group_name  = var.secondary_subnet_group_name
  security_group_ids = var.secondary_security_group_ids

  node_type                  = var.secondary_node_type
  num_cache_clusters         = var.secondary_num_cache_clusters
  kms_key_id                 = var.secondary_kms_key_id
  at_rest_encryption_enabled = true

  tags = merge(local.tags, {
    Name = local.secondary_replication_id
    Role = "secondary"
  })
}

# Without this, a copy that should survive the loss of a region would silently
# stay in the same region as the source.
data "aws_region" "current" {}

check "destination_is_another_region" {
  assert {
    condition     = !var.create_secondary || coalesce(var.destination_region, data.aws_region.current.region) != data.aws_region.current.region
    error_message = "The destination is in the same region as the source. Set destination_region."
  }
}
