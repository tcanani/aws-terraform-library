# =============================================================================
# AgentCore Stack Composition - Locals
# =============================================================================

locals {
  # Tags with composition metadata
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "agentcore-stack"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # Runtime environment variables with auto-injected component references
  runtime_env_vars = merge(
    var.runtime_environment_variables,
    var.create_memory ? {
      AGENTCORE_MEMORY_ID = module.memory[0].id
    } : {},
    var.create_gateway ? {
      AGENTCORE_GATEWAY_URL = module.gateway[0].config.gateway_url
    } : {}
  )
}
