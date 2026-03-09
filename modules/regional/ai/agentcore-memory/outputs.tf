# =============================================================================
# AgentCore Memory Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "AgentCore memory ID"
  value       = aws_bedrockagentcore_memory.this.id
}

output "arn" {
  description = "AgentCore memory ARN"
  value       = aws_bedrockagentcore_memory.this.arn
}

output "name" {
  description = "AgentCore memory name"
  value       = aws_bedrockagentcore_memory.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this AgentCore memory"
  value = {
    memory_id             = aws_bedrockagentcore_memory.this.id
    memory_arn            = aws_bedrockagentcore_memory.this.arn
    execution_role_arn    = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
    event_expiry_duration = local.event_expiry_duration
    strategy_ids = {
      for k, s in aws_bedrockagentcore_memory_strategy.this : k => {
        type = s.type
        name = s.name
      }
    }
  }
}
