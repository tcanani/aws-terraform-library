# =============================================================================
# SSM Parameter Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "SSM parameter ID"
  value       = aws_ssm_parameter.this.id
}

output "arn" {
  description = "SSM parameter ARN"
  value       = aws_ssm_parameter.this.arn
}

output "name" {
  description = "SSM parameter name (path)"
  value       = aws_ssm_parameter.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this SSM parameter"
  value = {
    type           = local.type
    version        = aws_ssm_parameter.this.version
    ssm_tier       = local.ssm_tier
    parameter_name = aws_ssm_parameter.this.name
  }
}
