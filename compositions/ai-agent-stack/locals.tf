# =============================================================================
# AI Agent Stack Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # Tags with composition metadata
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "ai-agent-stack"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # API Gateway routes wired to Lambda invoke ARN
  api_routes = {
    for key, route in var.api_routes : key => {
      method           = route.method
      path             = route.path
      integration_type = "AWS_PROXY"
      integration_uri  = module.lambda.config.invoke_arn
      jwt_authorizer   = route.public ? null : "cognito"
    }
  }

  # Lambda environment variables with Cognito and DynamoDB info
  lambda_env_vars = merge(
    var.lambda_environment_variables,
    {
      COGNITO_USER_POOL_ID = module.cognito.id
      COGNITO_CLIENT_ID    = module.cognito.config.client_id
    },
    var.create_dynamodb ? {
      DYNAMODB_TABLE_NAME = module.dynamodb[0].name
      DYNAMODB_TABLE_ARN  = module.dynamodb[0].arn
    } : {},
    var.create_s3 ? {
      S3_BUCKET_NAME = module.s3[0].name
      S3_BUCKET_ARN  = module.s3[0].arn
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
    var.create_s3 ? [
      {
        actions   = ["s3:ListBucket"]
        resources = [module.s3[0].arn]
      },
      {
        actions   = ["s3:DeleteObject", "s3:GetObject", "s3:PutObject"]
        resources = ["${module.s3[0].arn}/*"]
      }
    ] : [],
  )
}
