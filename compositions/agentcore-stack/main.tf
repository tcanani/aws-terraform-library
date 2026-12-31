# =============================================================================
# AgentCore Stack Composition - Main
# =============================================================================
# Combines: AgentCore Runtime, Memory (optional), Gateway (optional)
# Complete infrastructure for AI agents on Amazon Bedrock AgentCore.
# =============================================================================

# -----------------------------------------------------------------------------
# Runtime — Serverless Agent Hosting
# -----------------------------------------------------------------------------

module "runtime" {
  source  = "app.terraform.io/canani/module-agentcore-runtime/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  artifact_type    = var.artifact_type
  container_uri    = var.container_uri
  code_s3_bucket   = var.code_s3_bucket
  code_s3_prefix   = var.code_s3_prefix
  code_runtime     = var.code_runtime
  code_entry_point = var.code_entry_point

  environment_variables  = local.runtime_env_vars
  vpc_subnet_ids         = var.vpc_subnet_ids
  vpc_security_group_ids = var.vpc_security_group_ids

  jwt_discovery_url    = var.jwt_discovery_url
  jwt_allowed_audience = var.jwt_allowed_audience

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Memory — Context Persistence (optional)
# -----------------------------------------------------------------------------

module "memory" {
  source  = "app.terraform.io/canani/module-agentcore-memory/aws"
  version = "~> 1.0"
  count  = var.create_memory ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  strategies         = var.memory_strategies
  encryption_key_arn = var.memory_encryption_key_arn

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Gateway — Tool Integration (optional)
# -----------------------------------------------------------------------------

module "gateway" {
  source  = "app.terraform.io/canani/module-agentcore-gateway/aws"
  version = "~> 1.0"
  count  = var.create_gateway ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  targets      = var.gateway_targets
  interceptors = var.gateway_interceptors

  jwt_discovery_url    = var.jwt_discovery_url
  jwt_allowed_audience = var.jwt_allowed_audience

  tags = local.tags
}
