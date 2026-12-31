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

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:mock"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
  jwt_authorizers = {
    users = {
      issuer   = "https://idp.example.com"
      audience = ["app"]
    }
  }
  routes = {
    private = {
      method          = "GET"
      path            = "/me"
      integration_uri = "arn:aws:lambda:us-east-1:123456789012:function:app"
      jwt_authorizer  = "users"
    }
    health = {
      method          = "GET"
      path            = "/health"
      integration_uri = "arn:aws:lambda:us-east-1:123456789012:function:app"
    }
  }
}

run "routes_choose_their_authorizer" {
  command = apply

  assert {
    condition     = aws_apigatewayv2_route.this["private"].authorization_type == "JWT" && aws_apigatewayv2_route.this["private"].authorizer_id == aws_apigatewayv2_authorizer.jwt["users"].id
    error_message = "The route must require a token."
  }

  assert {
    condition     = aws_apigatewayv2_route.this["health"].authorization_type == "NONE"
    error_message = "Routes without an authorizer keep working as before."
  }
}

run "unknown_authorizer_is_rejected" {
  command = plan

  variables {
    jwt_authorizers = {}
  }

  expect_failures = [var.routes]
}
