# =============================================================================
# AgentCore Stack Example - Outputs
# =============================================================================

output "runtime_id" {
  description = "AgentCore runtime ID"
  value       = module.agent.runtime_id
}

output "runtime_name" {
  description = "AgentCore runtime name"
  value       = module.agent.runtime_name
}

output "memory_id" {
  description = "AgentCore memory ID"
  value       = module.agent.memory_id
}

output "config" {
  description = "Full stack configuration"
  value       = module.agent.config
}
