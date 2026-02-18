# =============================================================================
# S3 Bucket Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      versioning_enabled          = false
      intelligent_tiering_enabled = false
      access_logging_enabled      = false
      replication_enabled         = false
      object_lock_enabled         = false
    }
    starter = {
      versioning_enabled          = false
      intelligent_tiering_enabled = false
      access_logging_enabled      = false
      replication_enabled         = false
      object_lock_enabled         = false
    }
    standard = {
      versioning_enabled          = true
      intelligent_tiering_enabled = false
      access_logging_enabled      = true
      replication_enabled         = false
      object_lock_enabled         = false
    }
    enterprise = {
      versioning_enabled          = true
      intelligent_tiering_enabled = true
      access_logging_enabled      = true
      replication_enabled         = false # Requires destination bucket
      object_lock_enabled         = false # Requires explicit enablement
    }
  }

  defaults = {
    versioning_enabled          = false
    intelligent_tiering_enabled = false
    access_logging_enabled      = false
    replication_enabled         = false
    object_lock_enabled         = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  versioning_enabled          = coalesce(var.versioning_enabled, local.tier_config.versioning_enabled)
  intelligent_tiering_enabled = coalesce(var.intelligent_tiering_enabled, local.tier_config.intelligent_tiering_enabled)
  access_logging_enabled      = coalesce(var.access_logging_enabled, local.tier_config.access_logging_enabled)
  replication_enabled         = coalesce(var.replication_enabled, local.tier_config.replication_enabled) && var.replication_destination_bucket != null
  object_lock_enabled         = coalesce(var.object_lock_enabled, local.tier_config.object_lock_enabled)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  bucket_name = var.bucket_suffix != null ? "${var.name}-${var.environment}-${var.bucket_suffix}" : "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "s3-bucket"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # ---------------------------------------------------------------------------
  # Lifecycle Rules (merge tier defaults with user-provided)
  # ---------------------------------------------------------------------------
  # Default lifecycle rule for intelligent tiering
  intelligent_tiering_lifecycle = local.intelligent_tiering_enabled ? [{
    id      = "intelligent-tiering"
    enabled = true
    prefix  = ""
    tags    = {}
    transitions = [{
      days          = 0
      storage_class = "INTELLIGENT_TIERING"
    }]
    noncurrent_version_transitions         = []
    expiration_days                        = null
    noncurrent_version_expiration_days     = null
    expired_object_delete_marker           = false
    abort_incomplete_multipart_upload_days = 7
  }] : []

  # Combine user lifecycle rules with intelligent tiering if enabled
  all_lifecycle_rules = concat(var.lifecycle_rules, local.intelligent_tiering_lifecycle)
}
