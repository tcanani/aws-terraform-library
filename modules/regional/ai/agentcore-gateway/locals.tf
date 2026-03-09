# =============================================================================
# AgentCore Gateway Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      authorizer_type     = "AWS_IAM"
      enable_interceptors = false
    }
    starter = {
      authorizer_type     = "AWS_IAM"
      enable_interceptors = false
    }
    standard = {
      authorizer_type     = "CUSTOM_JWT"
      enable_interceptors = false
    }
    enterprise = {
      authorizer_type     = "CUSTOM_JWT"
      enable_interceptors = true
    }
  }

  defaults = {
    authorizer_type     = "AWS_IAM"
    enable_interceptors = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  authorizer_type     = coalesce(var.authorizer_type, local.tier_config.authorizer_type)
  enable_interceptors = var.enable_interceptors != null ? var.enable_interceptors : local.tier_config.enable_interceptors

  # Interceptors to use (only when enabled and provided)
  resolved_interceptors = local.enable_interceptors ? var.interceptors : []

  # IAM: create execution role if not provided
  create_role = var.execution_role_arn == null

  # Collect Lambda ARNs from targets for IAM policy
  target_lambda_arns = [
    for k, t in var.targets : t.lambda_arn
    if t.target_type == "lambda" && t.lambda_arn != null
  ]

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix  = "${var.name}-${var.environment}"
  gateway_name = local.name_prefix

  description = coalesce(
    var.description,
    "AgentCore gateway for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "agentcore-gateway"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
