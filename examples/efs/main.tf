# =============================================================================
# EFS Example
# =============================================================================
# Demonstrates an EFS file system with mount targets and an access point
# configured for a container workload. The access point enforces POSIX
# user/group permissions and creates the root directory automatically.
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

variable "vpc_id" {
  description = "VPC ID for the EFS mount target security group"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for mount targets (one per AZ)"
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Security group IDs allowed to access EFS (e.g., ECS tasks, EC2 instances)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# EFS File System
# -----------------------------------------------------------------------------

module "efs" {
  source  = "app.terraform.io/canani/module-efs/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id                     = var.vpc_id
  subnet_ids                 = var.subnet_ids
  allowed_security_group_ids = var.allowed_security_group_ids

  # Encryption at rest
  encrypted = true

  # Lifecycle policies for cost optimization
  lifecycle_policy_transition_to_ia      = "AFTER_30_DAYS"
  lifecycle_policy_transition_to_primary = "AFTER_1_ACCESS"

  # Access point for a container workload
  access_points = {
    containers = {
      posix_user = {
        uid = 1000
        gid = 1000
      }
      root_directory = {
        path = "/data/containers"
        creation_info = {
          owner_uid   = 1000
          owner_gid   = 1000
          permissions = "755"
        }
      }
    }
  }

  # Optional: override performance settings
  # performance_mode = "generalPurpose"
  # throughput_mode  = "elastic"

  tags = {
    Example = "efs"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "efs_id" {
  description = "EFS file system ID"
  value       = module.efs.id
}

output "efs_arn" {
  description = "EFS file system ARN"
  value       = module.efs.arn
}

output "efs_dns_name" {
  description = "EFS DNS name for mounting"
  value       = module.efs.config.dns_name
}

output "efs_security_group_id" {
  description = "EFS mount target security group ID"
  value       = module.efs.config.security_group_id
}

output "efs_access_point_ids" {
  description = "EFS access point IDs"
  value       = module.efs.config.access_point_ids
}

output "efs_config" {
  description = "Resolved EFS configuration"
  value       = module.efs.config
}
