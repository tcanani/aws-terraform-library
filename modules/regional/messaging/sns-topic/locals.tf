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
  create_kms_key    = local.enable_encryption && var.create_kms_key
  kms_master_key_id = !local.enable_encryption ? null : (
    local.create_kms_key ? aws_kms_key.this[0].arn : coalesce(var.kms_master_key_id, "alias/aws/sns")
  )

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
