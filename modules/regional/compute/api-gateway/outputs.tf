# =============================================================================
# API Gateway Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "API Gateway ID"
  value       = aws_apigatewayv2_api.this.id
}

output "arn" {
  description = "API Gateway ARN"
  value       = aws_apigatewayv2_api.this.arn
}

output "name" {
  description = "API Gateway name"
  value       = aws_apigatewayv2_api.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this API Gateway"
  value = {
    api_endpoint   = aws_apigatewayv2_api.this.api_endpoint
    execution_arn  = aws_apigatewayv2_api.this.execution_arn
    stage_id       = aws_apigatewayv2_stage.this.id
    log_group_name = local.enable_access_logs ? aws_cloudwatch_log_group.this[0].name : null
  }
}
