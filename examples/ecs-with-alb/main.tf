# =============================================================================
# ECS Fargate with ALB Example
# =============================================================================
# Demonstrates an ECS Fargate service behind an Application Load Balancer.
# Creates an ECS cluster, ALB with HTTPS, a target group, and an ECS service
# wired together for a production-ready container deployment.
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
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "alb_security_group_ids" {
  description = "Security group IDs for the ALB"
  type        = list(string)
}

variable "ecs_security_group_ids" {
  description = "Security group IDs for ECS tasks"
  type        = list(string)
}

variable "container_image" {
  description = "Container image URI (e.g., nginx:latest or ECR URI)"
  type        = string
  default     = "nginx:latest"
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
  default     = 80
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener (optional)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# ECS Cluster
# -----------------------------------------------------------------------------

module "ecs_cluster" {
  source  = "app.terraform.io/canani/module-ecs-cluster/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  tags = {
    Example = "ecs-with-alb"
  }
}

# -----------------------------------------------------------------------------
# ALB
# -----------------------------------------------------------------------------

module "alb" {
  source  = "app.terraform.io/canani/module-alb/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = var.vpc_id
  subnet_ids         = var.public_subnet_ids
  security_group_ids = var.alb_security_group_ids

  # HTTPS requires a certificate
  enable_https    = var.certificate_arn != null
  certificate_arn = var.certificate_arn

  # When no certificate, serve HTTP only
  enable_http            = true
  http_to_https_redirect = var.certificate_arn != null

  # Forward to target group instead of fixed response
  default_action_type      = "forward"
  default_target_group_arn = module.target_group.arn

  tags = {
    Example = "ecs-with-alb"
  }
}

# -----------------------------------------------------------------------------
# Target Group
# -----------------------------------------------------------------------------

module "target_group" {
  source  = "app.terraform.io/canani/module-target-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id = var.vpc_id

  # ECS Fargate uses IP target type
  target_type = "ip"
  port        = var.container_port
  protocol    = "HTTP"

  health_check_path = "/health"

  tags = {
    Example = "ecs-with-alb"
  }
}

# -----------------------------------------------------------------------------
# ECS Service
# -----------------------------------------------------------------------------

module "ecs_service" {
  source  = "app.terraform.io/canani/module-ecs-service/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  cluster_id         = module.ecs_cluster.id
  vpc_id             = var.vpc_id
  subnet_ids         = var.private_subnet_ids
  security_group_ids = var.ecs_security_group_ids

  container_image = var.container_image
  container_port  = var.container_port

  # Wire to ALB target group
  target_group_arn = module.target_group.arn

  # Optional: customize task size
  # cpu    = 512
  # memory = 1024

  # Optional: environment variables
  environment_variables = {
    APP_ENV = var.environment
  }

  tags = {
    Example = "ecs-with-alb"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "ecs_cluster_id" {
  description = "ECS cluster ID"
  value       = module.ecs_cluster.id
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs_cluster.name
}

output "ecs_service_id" {
  description = "ECS service ID"
  value       = module.ecs_service.id
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.ecs_service.name
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.dns_name
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.alb.arn
}

output "target_group_arn" {
  description = "Target group ARN"
  value       = module.target_group.arn
}

output "alb_config" {
  description = "Resolved ALB configuration"
  value       = module.alb.config
}
