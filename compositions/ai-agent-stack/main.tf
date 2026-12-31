# =============================================================================
# AI Agent Stack Composition - Main
# =============================================================================
# Combines: Cognito, Lambda, API Gateway, DynamoDB, S3, CloudWatch Logs
# Infrastructure base for AI agent applications — auth, compute, API,
# persistence, storage, and observability.
# =============================================================================

# -----------------------------------------------------------------------------
# Authentication — Cognito User Pool
# -----------------------------------------------------------------------------

module "cognito" {
  source  = "app.terraform.io/canani/module-cognito/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  callback_urls            = var.cognito_callback_urls
  logout_urls              = var.cognito_logout_urls
  domain_prefix            = var.cognito_domain_prefix
  allowed_oauth_flows      = var.cognito_allowed_oauth_flows
  allowed_oauth_scopes     = var.cognito_allowed_oauth_scopes
  auto_verified_attributes = ["email"]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Compute — Lambda Function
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
  permissions = [
    {
      statement_id = "AllowAPIGatewayInvoke"
      action       = "lambda:InvokeFunction"
      principal    = "apigateway.amazonaws.com"
      source_arn   = "${module.api_gateway.config.execution_arn}/*/*"
    }
  ]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# API — API Gateway
# -----------------------------------------------------------------------------

module "api_gateway" {
  source  = "app.terraform.io/canani/module-api-gateway/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  routes = local.api_routes

  jwt_authorizers = {
    cognito = {
      issuer   = "https://${nonsensitive(module.cognito.config.endpoint)}"
      audience = [nonsensitive(module.cognito.config.client_id)]
    }
  }

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Persistence — DynamoDB (optional)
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

# -----------------------------------------------------------------------------
# Storage — S3 Bucket (optional)
# -----------------------------------------------------------------------------

module "s3" {
  source  = "app.terraform.io/canani/module-s3-bucket/aws"
  version = "~> 1.0"
  count  = var.create_s3 ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Observability — CloudWatch Logs
# -----------------------------------------------------------------------------

module "cloudwatch_logs" {
  source  = "app.terraform.io/canani/module-cloudwatch-logs/aws"
  version = "~> 1.0"

  name        = "${var.name}-agent"
  environment = var.environment
  tier        = var.tier

  tags = local.tags
}
