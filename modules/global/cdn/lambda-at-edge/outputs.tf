# =============================================================================
# Lambda@Edge Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Lambda function ID"
  value       = aws_lambda_function.this.id
}

output "arn" {
  description = "Lambda function ARN"
  value       = aws_lambda_function.this.arn
}

output "name" {
  description = "Lambda function name"
  value       = aws_lambda_function.this.function_name
}

# -----------------------------------------------------------------------------
# Lambda@Edge Specific
# -----------------------------------------------------------------------------

output "qualified_arn" {
  description = "Qualified ARN (versioned) - required for CloudFront association"
  value       = aws_lambda_function.this.qualified_arn
}

output "version" {
  description = "Published version number"
  value       = aws_lambda_function.this.version
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this Lambda@Edge function"
  value = {
    qualified_arn      = aws_lambda_function.this.qualified_arn
    version            = aws_lambda_function.this.version
    event_type         = var.event_type
    execution_role_arn = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
    log_group_name     = aws_cloudwatch_log_group.this.name
    memory_size        = local.memory_size
    timeout            = local.timeout
  }
}
