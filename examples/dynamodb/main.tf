# =============================================================================
# DynamoDB Example
# =============================================================================
# Demonstrates a DynamoDB table with autoscaling, a Global Secondary Index,
# point-in-time recovery, and TTL. Uses PROVISIONED billing mode with
# read/write autoscaling for cost-effective high throughput.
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

# -----------------------------------------------------------------------------
# DynamoDB Table
# -----------------------------------------------------------------------------

module "dynamodb" {
  source  = "app.terraform.io/canani/module-dynamodb/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Primary key: composite key with hash + range
  hash_key      = "PK"
  hash_key_type = "S"
  range_key     = "SK"

  # Provisioned capacity with autoscaling
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5

  # Autoscaling
  enable_autoscaling    = true
  autoscaling_min_read  = 5
  autoscaling_max_read  = 100
  autoscaling_min_write = 5
  autoscaling_max_write = 50

  # Point-in-time recovery
  enable_pitr = true

  # TTL for automatic item expiration
  ttl_attribute = "ExpiresAt"

  # Global Secondary Index
  global_secondary_indexes = [
    {
      name            = "GSI1"
      hash_key        = "GSI1PK"
      hash_key_type   = "S"
      range_key       = "GSI1SK"
      range_key_type  = "S"
      projection_type = "ALL"
    }
  ]

  # Encryption (AWS owned key by default)
  enable_encryption = true

  # Optional: enable DynamoDB Streams
  # stream_enabled   = true
  # stream_view_type = "NEW_AND_OLD_IMAGES"

  # Global Tables replicas (enterprise tier)
  # Uncomment to create replicas in other regions:
  # replicas = ["eu-west-1", "ap-southeast-1"]

  tags = {
    Example = "dynamodb"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "table_id" {
  description = "DynamoDB table ID"
  value       = module.dynamodb.id
}

output "table_arn" {
  description = "DynamoDB table ARN"
  value       = module.dynamodb.arn
}

output "table_name" {
  description = "DynamoDB table name"
  value       = module.dynamodb.name
}

output "table_config" {
  description = "Resolved DynamoDB configuration"
  value       = module.dynamodb.config
}
