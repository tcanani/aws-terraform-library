# =============================================================================
# Lambda@Edge Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      memory_size        = 128
      timeout            = 5
      log_retention_days = 1
    }
    starter = {
      memory_size        = 128
      timeout            = 5
      log_retention_days = 7
    }
    standard = {
      memory_size        = 256
      timeout            = 15
      log_retention_days = 30
    }
    enterprise = {
      memory_size        = 512
      timeout            = 30
      log_retention_days = 90
    }
  }

  defaults = {
    memory_size        = 128
    timeout            = 5
    log_retention_days = 14
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Event Type Constraints
  # ---------------------------------------------------------------------------
  is_viewer_event = startswith(var.event_type, "viewer-")

  # Viewer events: max 5s timeout, max 128MB memory
  # Origin events: max 30s timeout, max 10240MB memory
  max_timeout = local.is_viewer_event ? 5 : 30
  max_memory  = local.is_viewer_event ? 128 : 10240

  # ---------------------------------------------------------------------------
  # Resolved Configuration (with constraint enforcement)
  # ---------------------------------------------------------------------------
  memory_size        = min(coalesce(var.memory_size, local.tier_config.memory_size), local.max_memory)
  timeout            = min(coalesce(var.timeout, local.tier_config.timeout), local.max_timeout)
  log_retention_days = coalesce(var.log_retention_days, local.tier_config.log_retention_days)

  # IAM: create execution role if not provided
  create_role = var.execution_role_arn == null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix   = "${var.name}-${var.environment}"
  function_name = "${local.name_prefix}-edge"

  description = coalesce(
    var.description,
    "Lambda@Edge function for ${local.name_prefix} (${var.event_type})"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "lambda-at-edge"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
