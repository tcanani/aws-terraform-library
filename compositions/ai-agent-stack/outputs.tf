# =============================================================================
# AI Agent Stack Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Cognito Outputs
# -----------------------------------------------------------------------------

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.cognito.id
}

output "cognito_user_pool_arn" {
  description = "Cognito User Pool ARN"
  value       = module.cognito.arn
}

output "cognito_client_id" {
  description = "Cognito App Client ID"
  sensitive   = true
  value       = module.cognito.config.client_id
}

output "cognito_endpoint" {
  description = "Cognito User Pool endpoint"
  sensitive   = true
  value       = module.cognito.config.endpoint
}

# -----------------------------------------------------------------------------
# Lambda Outputs
# -----------------------------------------------------------------------------

output "lambda_function_name" {
  description = "Lambda function name"
  value       = module.lambda.name
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = module.lambda.arn
}

output "lambda_invoke_arn" {
  description = "Lambda invoke ARN"
  value       = module.lambda.config.invoke_arn
}

# -----------------------------------------------------------------------------
# API Gateway Outputs
# -----------------------------------------------------------------------------

output "api_gateway_id" {
  description = "API Gateway ID"
  value       = module.api_gateway.id
}

output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = module.api_gateway.config.api_endpoint
}

output "api_execution_arn" {
  description = "API Gateway execution ARN"
  value       = module.api_gateway.config.execution_arn
}

# -----------------------------------------------------------------------------
# DynamoDB Outputs
# -----------------------------------------------------------------------------

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = var.create_dynamodb ? module.dynamodb[0].name : null
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  value       = var.create_dynamodb ? module.dynamodb[0].arn : null
}

# -----------------------------------------------------------------------------
# S3 Outputs
# -----------------------------------------------------------------------------

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = var.create_s3 ? module.s3[0].name : null
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = var.create_s3 ? module.s3[0].arn : null
}

# -----------------------------------------------------------------------------
# Observability Outputs
# -----------------------------------------------------------------------------

output "log_group_name" {
  description = "CloudWatch log group name"
  value       = module.cloudwatch_logs.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this AI agent stack"
  sensitive   = true
  value = {
    tier                 = var.tier
    cognito_user_pool_id = module.cognito.id
    cognito_client_id    = module.cognito.config.client_id
    api_endpoint         = module.api_gateway.config.api_endpoint
    lambda_function_name = module.lambda.name
    dynamodb_enabled     = var.create_dynamodb
    dynamodb_table_name  = var.create_dynamodb ? module.dynamodb[0].name : null
    s3_enabled           = var.create_s3
    s3_bucket_name       = var.create_s3 ? module.s3[0].name : null
  }
}
