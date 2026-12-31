# =============================================================================
# Serverless Tier Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "serverless-tier"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # ---------------------------------------------------------------------------
  # API Gateway Routes (wired to Lambda)
  # ---------------------------------------------------------------------------
  api_routes = {
    for key, route in var.api_routes : key => {
      method           = route.method
      path             = route.path
      integration_type = "AWS_PROXY"
      integration_uri  = module.lambda.config.invoke_arn
    }
  }

  # ---------------------------------------------------------------------------
  # Lambda Environment Variables (inject DynamoDB table name if created)
  # ---------------------------------------------------------------------------
  lambda_env_vars = merge(
    var.environment_variables,
    var.create_dynamodb ? {
      DYNAMODB_TABLE_NAME = module.dynamodb[0].name
      DYNAMODB_TABLE_ARN  = module.dynamodb[0].arn
    } : {}
  )

  # The function can use the resources created here, plus what the caller adds.
  lambda_policy_statements = concat(
    var.lambda_policy_statements,
    var.create_dynamodb ? [{
      actions = [
        "dynamodb:BatchGetItem",
        "dynamodb:BatchWriteItem",
        "dynamodb:ConditionCheckItem",
        "dynamodb:DeleteItem",
        "dynamodb:DescribeTable",
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:Query",
        "dynamodb:Scan",
        "dynamodb:UpdateItem",
      ]
      resources = [module.dynamodb[0].arn, "${module.dynamodb[0].arn}/index/*"]
    }] : [],
  )
}
