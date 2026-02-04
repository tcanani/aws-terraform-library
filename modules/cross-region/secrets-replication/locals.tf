# =============================================================================
# Secrets Manager Replication Module - Locals
# =============================================================================

locals {
  # Build a flat map of secret+region combinations for replication
  replications = {
    for pair in flatten([
      for secret_id in var.secret_ids : [
        for region in var.replica_regions : {
          key        = "${secret_id}-${region.region}"
          secret_id  = secret_id
          region     = region.region
          kms_key_id = region.kms_key_id
        }
      ]
    ]) : pair.key => pair
  }

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "secrets-replication"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
