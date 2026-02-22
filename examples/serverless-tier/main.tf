# =============================================================================
# Serverless Tier Composition
# =============================================================================
# Deploys a Lambda function with API Gateway and DynamoDB table. Perfect for
# building serverless APIs and event-driven applications.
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
  default     = "myapi"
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

# -----------------------------------------------------------------------------
# Serverless Tier Composition
# -----------------------------------------------------------------------------

module "serverless" {
  source  = "app.terraform.io/canani/composition-serverless-tier/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Lambda function
  runtime  = "python3.12"
  handler  = "index.handler"
  filename = "lambda.zip" # Path to your deployment package

  environment_variables = {
    TABLE_NAME = "${var.name}-${var.environment}"
    LOG_LEVEL  = "INFO"
  }

  # API Gateway
  create_api_gateway = true

  api_routes = {
    get_items = {
      method = "GET"
      path   = "/items"
    }
    create_item = {
      method = "POST"
      path   = "/items"
    }
    get_item = {
      method = "GET"
      path   = "/items/{id}"
    }
  }

  # DynamoDB
  create_dynamodb    = true
  dynamodb_hash_key  = "id"
  dynamodb_range_key = "created_at"

  # Optional: VPC-attached Lambda
  # vpc_subnet_ids         = ["subnet-abc123", "subnet-def456"]
  # vpc_security_group_ids = ["sg-abc123"]

  # Optional: Container-based Lambda
  # package_type = "Image"
  # image_uri    = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapi:latest"

  tags = {
    Example = "serverless-tier"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "lambda_function_name" {
  description = "Lambda function name"
  value       = module.serverless.lambda_function_name
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = module.serverless.lambda_function_arn
}

output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = module.serverless.api_endpoint
}

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = module.serverless.dynamodb_table_name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  value       = module.serverless.dynamodb_table_arn
}

output "config" {
  description = "Resolved serverless tier configuration"
  value       = module.serverless.config
}
