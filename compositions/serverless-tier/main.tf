# =============================================================================
# Serverless Tier Composition - Main
# =============================================================================
# Combines: Lambda, API Gateway, DynamoDB
# =============================================================================

# -----------------------------------------------------------------------------
# Lambda Function
# -----------------------------------------------------------------------------

module "lambda" {
  source  = "app.terraform.io/canani/module-lambda/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  runtime      = var.runtime
  handler      = var.handler
  filename     = var.filename
  s3_bucket    = var.s3_bucket
  s3_key       = var.s3_key
  image_uri    = var.image_uri
  package_type = var.package_type

  environment_variables = local.lambda_env_vars
  policy_statements     = local.lambda_policy_statements

  vpc_subnet_ids         = var.vpc_subnet_ids
  vpc_security_group_ids = var.vpc_security_group_ids

  # Allow API Gateway to invoke Lambda
  permissions = var.create_api_gateway ? [
    {
      statement_id = "AllowAPIGatewayInvoke"
      action       = "lambda:InvokeFunction"
      principal    = "apigateway.amazonaws.com"
      source_arn   = "${module.api_gateway[0].config.execution_arn}/*/*"
    }
  ] : []

  tags = local.tags
}

# -----------------------------------------------------------------------------
# API Gateway
# -----------------------------------------------------------------------------

module "api_gateway" {
  source  = "app.terraform.io/canani/module-api-gateway/aws"
  version = "~> 1.0"
  count  = var.create_api_gateway ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  routes = local.api_routes

  tags = local.tags
}

# -----------------------------------------------------------------------------
# DynamoDB Table
# -----------------------------------------------------------------------------

module "dynamodb" {
  source  = "app.terraform.io/canani/module-dynamodb/aws"
  version = "~> 1.0"
  count  = var.create_dynamodb ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  hash_key      = var.dynamodb_hash_key
  hash_key_type = var.dynamodb_hash_key_type
  range_key     = var.dynamodb_range_key

  tags = local.tags
}
