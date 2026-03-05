# =============================================================================
# Step Functions Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "State machine ID"
  value       = aws_sfn_state_machine.this.id
}

output "arn" {
  description = "State machine ARN"
  value       = aws_sfn_state_machine.this.arn
}

output "name" {
  description = "State machine name"
  value       = aws_sfn_state_machine.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this state machine"
  value = {
    type               = local.type
    execution_role_arn = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
    log_group_name     = local.logging_enabled ? aws_cloudwatch_log_group.this[0].name : null
    logging_level      = local.logging_level
    tracing_enabled    = local.tracing_enabled
    status             = aws_sfn_state_machine.this.status
  }
}
