# =============================================================================
# Multi-Agent Platform Example
# =============================================================================
# Full AI agent platform using the AWS Terraform Library.
# Combines: Cognito (auth), Lambda (compute), API Gateway (API),
# DynamoDB (state), S3 (documents), OpenSearch Serverless (vector search),
# Bedrock Knowledge Base (RAG), KMS (encryption), CloudWatch (observability).
#
# This example demonstrates how to build infrastructure for a multi-agent
# AI platform powered by Amazon Bedrock.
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
  default     = "agent-platform"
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
# KMS — Encryption key for sensitive resources
# -----------------------------------------------------------------------------

module "kms" {
  source  = "app.terraform.io/canani/module-kms/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  description = "Encryption key for AI agent platform"

  tags = local.tags
}

# -----------------------------------------------------------------------------
# AI Agent Stack — Auth + Compute + API + Persistence + Storage + Observability
# -----------------------------------------------------------------------------

module "agent_stack" {
  source  = "app.terraform.io/canani/composition-ai-agent-stack/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Cognito
  cognito_domain_prefix        = "${var.name}-${var.environment}"
  cognito_callback_urls        = ["http://localhost:3000/callback"]
  cognito_logout_urls          = ["http://localhost:3000/logout"]
  cognito_allowed_oauth_flows  = ["code"]
  cognito_allowed_oauth_scopes = ["openid", "email", "profile"]

  # Lambda
  runtime      = "python3.12"
  handler      = "index.handler"
  filename     = "lambda.zip"
  package_type = "Zip"

  lambda_environment_variables = {
    BEDROCK_KB_ID = module.bedrock_kb.id
    LOG_LEVEL     = "INFO"
  }

  # API Gateway
  api_routes = {
    chat = {
      method = "POST"
      path   = "/chat"
    }
    agents = {
      method = "GET"
      path   = "/agents"
    }
    agent_invoke = {
      method = "POST"
      path   = "/agents/{agentId}/invoke"
    }
    sessions = {
      method = "GET"
      path   = "/sessions"
    }
    session_detail = {
      method = "GET"
      path   = "/sessions/{sessionId}"
    }
  }

  # DynamoDB for agent sessions/state
  create_dynamodb    = true
  dynamodb_hash_key  = "session_id"
  dynamodb_range_key = "created_at"

  # S3 for documents/artifacts
  create_s3 = true

  tags = local.tags
}

# -----------------------------------------------------------------------------
# OpenSearch Serverless — Vector store for RAG
# -----------------------------------------------------------------------------

module "opensearch" {
  source  = "app.terraform.io/canani/module-opensearch-serverless/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  collection_type          = "VECTORSEARCH"
  kms_key_arn              = module.kms.arn
  access_policy_principals = [data.aws_caller_identity.current.arn]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Bedrock Knowledge Base — RAG with S3 + OpenSearch
# -----------------------------------------------------------------------------

module "bedrock_kb" {
  source  = "app.terraform.io/canani/module-bedrock-knowledge-base/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  collection_arn = module.opensearch.arn
  s3_bucket_arn  = module.agent_stack.s3_bucket_arn

  tags = local.tags
}

# -----------------------------------------------------------------------------
# SSM Parameters — Configuration store
# -----------------------------------------------------------------------------

module "ssm_api_endpoint" {
  source  = "app.terraform.io/canani/module-ssm-parameter/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  parameter_name = "/${var.name}/${var.environment}/api-endpoint"
  value          = module.agent_stack.api_endpoint
  description    = "AI Agent Platform API endpoint"

  tags = local.tags
}

module "ssm_cognito_pool_id" {
  source  = "app.terraform.io/canani/module-ssm-parameter/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  parameter_name = "/${var.name}/${var.environment}/cognito-pool-id"
  value          = module.agent_stack.cognito_user_pool_id
  description    = "Cognito User Pool ID"

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Data Sources
# -----------------------------------------------------------------------------

data "aws_caller_identity" "current" {}

# -----------------------------------------------------------------------------
# Locals
# -----------------------------------------------------------------------------

locals {
  tags = {
    Project     = var.name
    Environment = var.environment
    Example     = "multi-agent-platform"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "api_endpoint" {
  description = "API Gateway endpoint for the agent platform"
  value       = module.agent_stack.api_endpoint
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.agent_stack.cognito_user_pool_id
}

output "cognito_client_id" {
  description = "Cognito App Client ID"
  sensitive   = true
  value       = module.agent_stack.cognito_client_id
}

output "opensearch_collection_endpoint" {
  description = "OpenSearch Serverless collection endpoint"
  value       = module.opensearch.config.collection_endpoint
}

output "bedrock_knowledge_base_id" {
  description = "Bedrock Knowledge Base ID"
  value       = module.bedrock_kb.id
}

output "s3_bucket_name" {
  description = "S3 bucket for documents"
  value       = module.agent_stack.s3_bucket_name
}

output "dynamodb_table_name" {
  description = "DynamoDB table for sessions"
  value       = module.agent_stack.dynamodb_table_name
}
