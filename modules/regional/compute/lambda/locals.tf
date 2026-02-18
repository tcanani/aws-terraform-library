# =============================================================================
# Lambda Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      memory_size  = 128
      timeout      = 30
      tracing_mode = "PassThrough"
      vpc_enabled  = false
    }
    starter = {
      memory_size  = 128
      timeout      = 30
      tracing_mode = "PassThrough"
      vpc_enabled  = false
    }
    standard = {
      memory_size  = 256
      timeout      = 60
      tracing_mode = "Active"
      vpc_enabled  = false
    }
    enterprise = {
      memory_size  = 512
      timeout      = 120
      tracing_mode = "Active"
      vpc_enabled  = true
    }
  }

  defaults = {
    memory_size  = 128
    timeout      = 30
    tracing_mode = "PassThrough"
    vpc_enabled  = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  memory_size  = coalesce(var.memory_size, local.tier_config.memory_size)
  timeout      = coalesce(var.timeout, local.tier_config.timeout)
  tracing_mode = coalesce(var.tracing_mode, local.tier_config.tracing_mode)

  # VPC: use provided subnets/SGs, or empty if tier doesn't support VPC
  vpc_enabled = length(var.vpc_subnet_ids) > 0 && length(var.vpc_security_group_ids) > 0

  # IAM: create execution role if not provided
  create_role = var.execution_role_arn == null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix   = "${var.name}-${var.environment}"
  function_name = local.name_prefix

  description = coalesce(
    var.description,
    "Lambda function for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "lambda"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
