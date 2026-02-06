# =============================================================================
# Serverless Tier Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Lambda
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

output "lambda_log_group_name" {
  description = "Lambda CloudWatch log group name"
  value       = module.lambda.config.log_group_name
}

# -----------------------------------------------------------------------------
# API Gateway
# -----------------------------------------------------------------------------

output "api_gateway_id" {
  description = "API Gateway ID"
  value       = var.create_api_gateway ? module.api_gateway[0].id : null
}

output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = var.create_api_gateway ? module.api_gateway[0].config.api_endpoint : null
}

output "api_execution_arn" {
  description = "API Gateway execution ARN"
  value       = var.create_api_gateway ? module.api_gateway[0].config.execution_arn : null
}

# -----------------------------------------------------------------------------
# DynamoDB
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
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this serverless tier"
  value = {
    tier                 = var.tier
    api_gateway_enabled  = var.create_api_gateway
    dynamodb_enabled     = var.create_dynamodb
    package_type         = var.package_type
    vpc_attached         = length(var.vpc_subnet_ids) > 0
    api_endpoint         = var.create_api_gateway ? module.api_gateway[0].config.api_endpoint : null
    lambda_function_name = module.lambda.name
  }
}
