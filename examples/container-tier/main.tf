# =============================================================================
# Container Tier Composition
# =============================================================================
# Deploys an ECS Fargate service with ECR repository and VPC endpoints.
# Requires an existing VPC with private subnets and security groups.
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
  default     = "myapp"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs for ECS tasks"
  type        = list(string)
}

variable "container_image" {
  description = "Container image URI"
  type        = string
  default     = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
  default     = 8080
}

# -----------------------------------------------------------------------------
# Container Tier Composition
# -----------------------------------------------------------------------------

module "containers" {
  source  = "app.terraform.io/canani/composition-container-tier/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # Networking
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids
  security_group_ids = var.security_group_ids

  # Container
  container_image = var.container_image
  container_port  = var.container_port

  # ECR repository
  create_ecr = true

  # VPC endpoints for Fargate in private subnets
  enable_vpc_endpoints = true

  # Environment variables
  environment_variables = {
    APP_ENV  = var.environment
    APP_PORT = tostring(var.container_port)
  }

  # Optional: Override tier defaults
  # desired_count      = 3
  # enable_autoscaling = true
  # target_group_arn   = "arn:aws:elasticloadbalancing:..."

  tags = {
    Example = "container-tier"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = module.containers.ecr_repository_url
}

output "cluster_name" {
  description = "ECS cluster name"
  value       = module.containers.cluster_name
}

output "service_name" {
  description = "ECS service name"
  value       = module.containers.service_name
}

output "task_definition_arn" {
  description = "Task definition ARN"
  value       = module.containers.task_definition_arn
}

output "log_group_name" {
  description = "CloudWatch log group name"
  value       = module.containers.log_group_name
}

output "config" {
  description = "Resolved container tier configuration"
  value       = module.containers.config
}
