# =============================================================================
# Step Functions Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      type                   = "EXPRESS"
      logging_level          = "OFF"
      include_execution_data = false
      log_retention_days     = 7
      tracing_enabled        = false
    }
    starter = {
      type                   = "EXPRESS"
      logging_level          = "ERROR"
      include_execution_data = false
      log_retention_days     = 14
      tracing_enabled        = false
    }
    standard = {
      type                   = "STANDARD"
      logging_level          = "ALL"
      include_execution_data = false
      log_retention_days     = 30
      tracing_enabled        = false
    }
    enterprise = {
      type                   = "STANDARD"
      logging_level          = "ALL"
      include_execution_data = true
      log_retention_days     = 90
      tracing_enabled        = true
    }
  }

  defaults = {
    type                   = "STANDARD"
    logging_level          = "OFF"
    include_execution_data = false
    log_retention_days     = 14
    tracing_enabled        = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  type                   = coalesce(var.type, local.tier_config.type)
  logging_level          = coalesce(var.logging_level, local.tier_config.logging_level)
  log_retention_days     = coalesce(var.log_retention_days, local.tier_config.log_retention_days)
  tracing_enabled        = coalesce(var.tracing_enabled, local.tier_config.tracing_enabled)
  include_execution_data = coalesce(var.include_execution_data, local.tier_config.include_execution_data)

  # Logging: create log group only when logging is enabled
  logging_enabled = local.logging_level != "OFF"

  # IAM: create execution role if not provided
  create_role = var.execution_role_arn == null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix        = "${var.name}-${var.environment}"
  state_machine_name = local.name_prefix

  description = coalesce(
    var.description,
    "Step Functions state machine for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "step-functions"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
