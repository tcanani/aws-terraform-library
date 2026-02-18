# =============================================================================
# SNS Topic Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      kms_encryption = false
      fifo_topic     = false
    }
    starter = {
      kms_encryption = false
      fifo_topic     = false
    }
    standard = {
      kms_encryption = true
      fifo_topic     = false
    }
    enterprise = {
      kms_encryption = true
      fifo_topic     = false
    }
  }

  defaults = {
    kms_encryption = false
    fifo_topic     = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_encryption = coalesce(var.enable_encryption, local.tier_config.kms_encryption)
  kms_master_key_id = local.enable_encryption ? coalesce(var.kms_master_key_id, "alias/aws/sns") : null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  topic_name  = var.fifo_topic ? "${local.name_prefix}.fifo" : local.name_prefix

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "sns-topic"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
