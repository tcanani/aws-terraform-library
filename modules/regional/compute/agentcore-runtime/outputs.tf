# =============================================================================
# AgentCore Runtime Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "AgentCore runtime ID"
  value       = aws_bedrockagentcore_agent_runtime.this.agent_runtime_id
}

output "arn" {
  description = "AgentCore runtime ARN"
  value       = aws_bedrockagentcore_agent_runtime.this.agent_runtime_arn
}

output "name" {
  description = "AgentCore runtime name"
  value       = aws_bedrockagentcore_agent_runtime.this.agent_runtime_name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this AgentCore runtime"
  value = {
    runtime_id         = aws_bedrockagentcore_agent_runtime.this.agent_runtime_id
    runtime_arn        = aws_bedrockagentcore_agent_runtime.this.agent_runtime_arn
    execution_role_arn = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
    network_mode       = local.network_mode
    server_protocol    = local.server_protocol
  }
}
