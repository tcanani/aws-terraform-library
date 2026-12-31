# =============================================================================
# SQS Queue Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      kms_encryption             = false
      message_retention_seconds  = 86400 # 1 day
      create_dlq                 = false
      max_receive_count          = 3
      visibility_timeout_seconds = 30
    }
    starter = {
      kms_encryption             = false
      message_retention_seconds  = 345600 # 4 days
      create_dlq                 = false
      max_receive_count          = 3
      visibility_timeout_seconds = 30
    }
    standard = {
      kms_encryption             = true
      message_retention_seconds  = 1209600 # 14 days
      create_dlq                 = true
      max_receive_count          = 5
      visibility_timeout_seconds = 60
    }
    enterprise = {
      kms_encryption             = true
      message_retention_seconds  = 1209600 # 14 days
      create_dlq                 = true
      max_receive_count          = 5
      visibility_timeout_seconds = 120
    }
  }

  defaults = {
    kms_encryption             = false
    message_retention_seconds  = 345600 # 4 days
    create_dlq                 = false
    max_receive_count          = 3
    visibility_timeout_seconds = 30
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  enable_encryption = coalesce(var.enable_encryption, local.tier_config.kms_encryption)
  create_kms_key    = local.enable_encryption && var.create_kms_key
  kms_master_key_id = !local.enable_encryption ? null : (
    local.create_kms_key ? aws_kms_key.this[0].arn : coalesce(var.kms_master_key_id, "alias/aws/sqs")
  )
  message_retention_seconds  = coalesce(var.message_retention_seconds, local.tier_config.message_retention_seconds)
  visibility_timeout_seconds = coalesce(var.visibility_timeout_seconds, local.tier_config.visibility_timeout_seconds)
  create_dlq                 = coalesce(var.create_dlq, local.tier_config.create_dlq)
  max_receive_count          = coalesce(var.max_receive_count, local.tier_config.max_receive_count)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  queue_name  = var.fifo_queue ? "${local.name_prefix}.fifo" : local.name_prefix
  dlq_name    = var.fifo_queue ? "${local.name_prefix}-dlq.fifo" : "${local.name_prefix}-dlq"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "sqs-queue"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
