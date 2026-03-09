# =============================================================================
# AgentCore Gateway Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "AgentCore gateway ID"
  value       = aws_bedrockagentcore_gateway.this.gateway_id
}

output "arn" {
  description = "AgentCore gateway ARN"
  value       = aws_bedrockagentcore_gateway.this.gateway_arn
}

output "name" {
  description = "AgentCore gateway name"
  value       = aws_bedrockagentcore_gateway.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this AgentCore gateway"
  value = {
    gateway_id         = aws_bedrockagentcore_gateway.this.gateway_id
    gateway_arn        = aws_bedrockagentcore_gateway.this.gateway_arn
    gateway_url        = aws_bedrockagentcore_gateway.this.gateway_url
    execution_role_arn = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
    authorizer_type    = local.authorizer_type
    target_ids = {
      for k, t in aws_bedrockagentcore_gateway_target.this : k => t.target_id
    }
  }
}
