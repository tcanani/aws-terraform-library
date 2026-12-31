# =============================================================================
# DynamoDB Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      billing_mode          = "PAY_PER_REQUEST"
      enable_pitr           = false
      enable_encryption     = false
      enable_autoscaling    = false
      autoscaling_min_read  = 5
      autoscaling_max_read  = 100
      autoscaling_min_write = 5
      autoscaling_max_write = 100
    }
    starter = {
      billing_mode          = "PAY_PER_REQUEST"
      enable_pitr           = false
      enable_encryption     = false
      enable_autoscaling    = false
      autoscaling_min_read  = 5
      autoscaling_max_read  = 100
      autoscaling_min_write = 5
      autoscaling_max_write = 100
    }
    standard = {
      billing_mode          = "PROVISIONED"
      enable_pitr           = true
      enable_encryption     = true
      enable_autoscaling    = true
      autoscaling_min_read  = 5
      autoscaling_max_read  = 100
      autoscaling_min_write = 5
      autoscaling_max_write = 100
    }
    enterprise = {
      billing_mode          = "PROVISIONED"
      enable_pitr           = true
      enable_encryption     = true
      enable_autoscaling    = true
      autoscaling_min_read  = 10
      autoscaling_max_read  = 1000
      autoscaling_min_write = 10
      autoscaling_max_write = 1000
    }
  }

  defaults = {
    billing_mode          = "PAY_PER_REQUEST"
    enable_pitr           = false
    enable_encryption     = false
    enable_autoscaling    = false
    autoscaling_min_read  = 5
    autoscaling_max_read  = 100
    autoscaling_min_write = 5
    autoscaling_max_write = 100
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  billing_mode       = coalesce(var.billing_mode, local.tier_config.billing_mode)
  enable_pitr        = coalesce(var.enable_pitr, local.tier_config.enable_pitr)
  enable_encryption  = coalesce(var.enable_encryption, local.tier_config.enable_encryption)
  enable_autoscaling = coalesce(var.enable_autoscaling, local.tier_config.enable_autoscaling)

  autoscaling_min_read  = coalesce(var.autoscaling_min_read, local.tier_config.autoscaling_min_read)
  autoscaling_max_read  = coalesce(var.autoscaling_max_read, local.tier_config.autoscaling_max_read)
  autoscaling_min_write = coalesce(var.autoscaling_min_write, local.tier_config.autoscaling_min_write)
  autoscaling_max_write = coalesce(var.autoscaling_max_write, local.tier_config.autoscaling_max_write)

  # Read/write capacity defaults for provisioned mode
  read_capacity  = local.billing_mode == "PROVISIONED" ? coalesce(var.read_capacity, local.autoscaling_min_read) : null
  write_capacity = local.billing_mode == "PROVISIONED" ? coalesce(var.write_capacity, local.autoscaling_min_write) : null

  # Auto scaling only makes sense with provisioned billing
  autoscaling_enabled = local.enable_autoscaling && local.billing_mode == "PROVISIONED"

  index_autoscaling = merge([
    for index in var.global_secondary_indexes : {
      "${index.name}-read"  = { index = index.name, capacity = "Read", min = local.autoscaling_min_read, max = local.autoscaling_max_read }
      "${index.name}-write" = { index = index.name, capacity = "Write", min = local.autoscaling_min_write, max = local.autoscaling_max_write }
    } if local.autoscaling_enabled
  ]...)

  # Encryption type resolution
  # false = AWS owned key, true without CMK = AWS managed key, true with CMK = customer managed key
  sse_enabled    = local.enable_encryption || var.kms_key_arn != null
  sse_kms_key_id = var.kms_key_arn

  # ---------------------------------------------------------------------------
  # Attribute Definitions
  # ---------------------------------------------------------------------------
  # Keys of the table and of the local indexes. Each global index declares its own
  hash_key_attr = [{
    name = var.hash_key
    type = var.hash_key_type
  }]

  range_key_attr = var.range_key != null ? [{
    name = var.range_key
    type = var.range_key_type
  }] : []

  lsi_range_attrs = [for lsi in var.local_secondary_indexes : {
    name = lsi.range_key
    type = lsi.range_key_type
  }]

  all_attributes_raw = concat(
    local.hash_key_attr,
    local.range_key_attr,
    local.lsi_range_attrs,
  )

  # Deduplicate attributes by name
  all_attributes = values({ for attr in local.all_attributes_raw : attr.name => attr })

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  table_name  = local.name_prefix

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "dynamodb"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
