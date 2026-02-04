# =============================================================================
# RDS Global Cluster Module - Locals
# =============================================================================

locals {
  global_cluster_id    = "${var.name}-${var.environment}-global"
  secondary_cluster_id = "${var.name}-${var.environment}-secondary"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "rds-global-cluster"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
