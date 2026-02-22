# =============================================================================
# Lambda with API Gateway Example
# =============================================================================
# Demonstrates a Lambda function behind an HTTP API Gateway.
# Creates a Lambda function with a deployment package and an API Gateway
# HTTP API with a GET /hello route that invokes the function.
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "example"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "lambda_filename" {
  description = "Path to the Lambda deployment package (.zip)"
  type        = string
  default     = "lambda.zip"
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.12"
}

variable "lambda_handler" {
  description = "Lambda function handler"
  type        = string
  default     = "index.handler"
}

# -----------------------------------------------------------------------------
# Lambda Function
# -----------------------------------------------------------------------------

module "lambda" {
  source  = "app.terraform.io/canani/module-lambda/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  filename = var.lambda_filename
  runtime  = var.lambda_runtime
  handler  = var.lambda_handler

  description = "API handler for ${var.name}"

  environment_variables = {
    APP_ENV = var.environment
  }

  # Grant API Gateway permission to invoke the function
  permissions = [
    {
      statement_id = "AllowAPIGatewayInvoke"
      principal    = "apigateway.amazonaws.com"
      source_arn   = "${module.api_gateway.config.execution_arn}/*/*"
    }
  ]

  # Optional: customize memory and timeout
  # memory_size = 256
  # timeout     = 30

  tags = {
    Example = "lambda-api-gateway"
  }
}

# -----------------------------------------------------------------------------
# API Gateway HTTP API
# -----------------------------------------------------------------------------

module "api_gateway" {
  source  = "app.terraform.io/canani/module-api-gateway/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  protocol_type = "HTTP"
  description   = "HTTP API for ${var.name}"

  cors_configuration = {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "OPTIONS"]
    allow_headers = ["Content-Type", "Authorization"]
  }

  routes = {
    hello = {
      method           = "GET"
      path             = "/hello"
      integration_type = "AWS_PROXY"
      integration_uri  = module.lambda.arn
    }
  }

  tags = {
    Example = "lambda-api-gateway"
  }
}

# -----------------------------------------------------------------------------
# Outputs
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

output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = module.api_gateway.config.api_endpoint
}

output "api_id" {
  description = "API Gateway ID"
  value       = module.api_gateway.id
}

output "hello_url" {
  description = "Full URL for the /hello endpoint"
  value       = "${module.api_gateway.config.api_endpoint}/hello"
}
