# =============================================================================
# AgentCore Runtime Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      network_mode         = "PUBLIC"
      server_protocol      = "HTTP"
      enable_jwt_auth      = false
      idle_session_timeout = 900
      max_lifetime         = 28800
    }
    starter = {
      network_mode         = "PUBLIC"
      server_protocol      = "MCP"
      enable_jwt_auth      = false
      idle_session_timeout = 900
      max_lifetime         = 28800
    }
    standard = {
      network_mode         = "VPC"
      server_protocol      = "MCP"
      enable_jwt_auth      = true
      idle_session_timeout = 900
      max_lifetime         = 28800
    }
    enterprise = {
      network_mode         = "VPC"
      server_protocol      = "A2A"
      enable_jwt_auth      = true
      idle_session_timeout = 1800
      max_lifetime         = 28800
    }
  }

  defaults = {
    network_mode         = "PUBLIC"
    server_protocol      = "MCP"
    enable_jwt_auth      = false
    idle_session_timeout = 900
    max_lifetime         = 28800
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  network_mode         = coalesce(var.network_mode, local.tier_config.network_mode)
  server_protocol      = coalesce(var.server_protocol, local.tier_config.server_protocol)
  enable_jwt_auth      = var.enable_jwt_auth != null ? var.enable_jwt_auth : local.tier_config.enable_jwt_auth
  idle_session_timeout = coalesce(var.idle_session_timeout, local.tier_config.idle_session_timeout)
  max_lifetime         = coalesce(var.max_lifetime, local.tier_config.max_lifetime)

  # VPC mode requires subnets and security groups
  vpc_enabled = local.network_mode == "VPC"

  # IAM: create execution role if not provided
  create_role = var.execution_role_arn == null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix  = "${var.name}-${var.environment}"
  runtime_name = replace(local.name_prefix, "-", "_")

  description = coalesce(
    var.description,
    "AgentCore runtime for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "agentcore-runtime"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # Inference profiles route requests to other regions, so they need the
  # profile and the model in every region
  model_arns = var.model_arns != null ? var.model_arns : [
    "arn:aws:bedrock:*::foundation-model/*",
    "arn:aws:bedrock:*:${data.aws_caller_identity.current.account_id}:inference-profile/*",
    "arn:aws:bedrock:*:${data.aws_caller_identity.current.account_id}:application-inference-profile/*",
  ]
}
