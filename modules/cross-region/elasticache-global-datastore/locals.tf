# =============================================================================
# ElastiCache Global Datastore Module - Locals
# =============================================================================

locals {
  global_datastore_id      = "${var.name}-${var.environment}-${var.suffix}"
  secondary_replication_id = "${var.name}-${var.environment}-secondary"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "elasticache-global-datastore"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
