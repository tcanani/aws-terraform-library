# =============================================================================
# AgentCore Stack Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Runtime Outputs
# -----------------------------------------------------------------------------

output "runtime_id" {
  description = "AgentCore runtime ID"
  value       = module.runtime.id
}

output "runtime_arn" {
  description = "AgentCore runtime ARN"
  value       = module.runtime.arn
}

output "runtime_name" {
  description = "AgentCore runtime name"
  value       = module.runtime.name
}

# -----------------------------------------------------------------------------
# Memory Outputs
# -----------------------------------------------------------------------------

output "memory_id" {
  description = "AgentCore memory ID"
  value       = var.create_memory ? module.memory[0].id : null
}

output "memory_arn" {
  description = "AgentCore memory ARN"
  value       = var.create_memory ? module.memory[0].arn : null
}

# -----------------------------------------------------------------------------
# Gateway Outputs
# -----------------------------------------------------------------------------

output "gateway_id" {
  description = "AgentCore gateway ID"
  value       = var.create_gateway ? module.gateway[0].id : null
}

output "gateway_url" {
  description = "AgentCore gateway MCP endpoint URL"
  value       = var.create_gateway ? module.gateway[0].config.gateway_url : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this AgentCore stack"
  value = {
    tier             = var.tier
    runtime_id       = module.runtime.id
    runtime_protocol = module.runtime.config.server_protocol
    memory_enabled   = var.create_memory
    memory_id        = var.create_memory ? module.memory[0].id : null
    gateway_enabled  = var.create_gateway
    gateway_url      = var.create_gateway ? module.gateway[0].config.gateway_url : null
  }
}
