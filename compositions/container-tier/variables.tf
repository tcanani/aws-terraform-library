# =============================================================================
# Container Tier Composition - Variables
# =============================================================================

# -----------------------------------------------------------------------------
# Required Variables
# -----------------------------------------------------------------------------

variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (dev/staging/production)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be one of: dev, staging, production"
  }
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
  description = "Container image URI (e.g., 123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest)"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
}

# -----------------------------------------------------------------------------
# Tier Configuration
# -----------------------------------------------------------------------------

variable "tier" {
  description = "Preset tier (starter/standard/enterprise) or null for custom"
  type        = string
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# ECR Configuration
# -----------------------------------------------------------------------------

variable "create_ecr" {
  description = "Create an ECR repository"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# ECS Configuration
# -----------------------------------------------------------------------------

variable "desired_count" {
  description = "Desired number of ECS tasks (overrides tier default)"
  type        = number
  default     = null
}

variable "enable_autoscaling" {
  description = "Enable application autoscaling (overrides tier default)"
  type        = bool
  default     = null
}

variable "target_group_arn" {
  description = "Target group ARN for load balancer integration (optional)"
  type        = string
  default     = null
}

variable "environment_variables" {
  description = "Environment variables for the container"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secrets for the container (map of name to Secrets Manager or SSM Parameter ARN)"
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# VPC Endpoints Configuration
# -----------------------------------------------------------------------------

variable "enable_vpc_endpoints" {
  description = "Create VPC endpoints for Fargate in private subnets"
  type        = bool
  default     = true
}

variable "endpoint_subnet_ids" {
  description = "Subnet IDs for VPC endpoints (defaults to subnet_ids if not provided)"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
