mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      region = "us-east-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:mock"
    }
  }

  mock_resource "aws_lambda_function" {
    defaults = {
      arn        = "arn:aws:lambda:us-east-1:123456789012:function:app"
      invoke_arn = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:123456789012:function:app/invocations"
    }
  }

  mock_resource "aws_apigatewayv2_api" {
    defaults = {
      execution_arn = "arn:aws:execute-api:us-east-1:123456789012:abc"
    }
  }

  mock_resource "aws_dynamodb_table" {
    defaults = {
      arn = "arn:aws:dynamodb:us-east-1:123456789012:table/app-dev"
    }
  }

  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::app-dev"
    }
  }
}

variables {
  name            = "app"
  environment     = "dev"
  filename        = "lambda.zip"
  runtime         = "nodejs22.x"
  handler         = "index.handler"
  create_dynamodb = true
  create_s3       = true
  api_routes = {
    chat   = { method = "POST", path = "/chat" }
    health = { method = "GET", path = "/health", public = true }
  }
}

run "routes_need_a_token_unless_public" {
  command = plan

  assert {
    condition     = local.api_routes["chat"].jwt_authorizer == "cognito" && local.api_routes["health"].jwt_authorizer == null
    error_message = "Cognito must protect the API, except for the routes marked as public."
  }
}

run "function_can_use_its_table_and_bucket" {
  command = apply

  assert {
    condition = alltrue([
      for arn in ["arn:aws:dynamodb:us-east-1:123456789012:table/app-dev", "arn:aws:s3:::app-dev", "arn:aws:s3:::app-dev/*"] :
      contains(flatten(local.lambda_policy_statements[*].resources), arn)
    ])
    error_message = "The function receives the names of these resources, so it needs access to them."
  }
}
