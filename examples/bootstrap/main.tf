# =============================================================================
# Bootstrap Example — Terraform State Backend
# =============================================================================
# Run this ONCE before deploying any other infrastructure.
# Creates S3 bucket + DynamoDB table for Terraform remote state.
#
# After applying, copy the backend_config output into your projects:
#
#   terraform {
#     backend "s3" {
#       bucket         = "<from output>"
#       key            = "myproject/terraform.tfstate"
#       dynamodb_table = "<from output>"
#       region         = "us-east-1"
#       encrypt        = true
#     }
#   }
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
  description = "Organization/project name"
  type        = string
  default     = "mycompany"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

# -----------------------------------------------------------------------------
# Terraform Backend (Bootstrap)
# -----------------------------------------------------------------------------

module "terraform_backend" {
  source  = "app.terraform.io/canani/module-terraform-backend/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = "starter"

  tags = {
    Example = "bootstrap"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "bucket_name" {
  description = "S3 bucket name for Terraform state"
  value       = module.terraform_backend.name
}

output "dynamodb_table" {
  description = "DynamoDB table name for state locking"
  value       = module.terraform_backend.config.dynamodb_table_name
}

output "backend_config" {
  description = "Copy this into your backend.tf"
  value       = module.terraform_backend.backend_config
}

output "full_config" {
  description = "Full resolved configuration"
  value       = module.terraform_backend.config
}
