# =============================================================================
# ECS Service Module - Variables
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

variable "cluster_id" {
  description = "ECS cluster ID to deploy the service into"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the service"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the service (typically private subnets)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for the service"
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
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Task Configuration
# -----------------------------------------------------------------------------

variable "cpu" {
  description = "Task CPU units (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.cpu == null || contains([256, 512, 1024, 2048, 4096], var.cpu)
    error_message = "cpu must be one of: 256, 512, 1024, 2048, 4096"
  }
}

variable "memory" {
  description = "Task memory in MiB (overrides tier default)"
  type        = number
  default     = null
}

variable "desired_count" {
  description = "Desired number of tasks (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.desired_count == null || var.desired_count >= 0
    error_message = "desired_count must be >= 0"
  }
}

# -----------------------------------------------------------------------------
# Autoscaling Configuration
# -----------------------------------------------------------------------------

variable "enable_autoscaling" {
  description = "Enable application autoscaling (overrides tier default)"
  type        = bool
  default     = null
}

variable "min_count" {
  description = "Minimum number of tasks for autoscaling (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.min_count == null || var.min_count >= 1
    error_message = "min_count must be >= 1"
  }
}

variable "max_count" {
  description = "Maximum number of tasks for autoscaling (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.max_count == null || var.max_count >= 1
    error_message = "max_count must be >= 1"
  }
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "target_group_arn" {
  description = "Target group ARN for load balancer integration (optional)"
  type        = string
  default     = null
}

variable "assign_public_ip" {
  description = "Assign public IP to tasks"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Deployment Configuration
# -----------------------------------------------------------------------------

variable "enable_circuit_breaker" {
  description = "Enable deployment circuit breaker (overrides tier default)"
  type        = bool
  default     = null
}

variable "health_check_grace_period" {
  description = "Health check grace period in seconds (when target group is attached)"
  type        = number
  default     = 60

  validation {
    condition     = var.health_check_grace_period >= 0
    error_message = "health_check_grace_period must be >= 0"
  }
}

# -----------------------------------------------------------------------------
# IAM
# -----------------------------------------------------------------------------

variable "task_execution_role_arn" {
  description = "Task execution role ARN (created automatically if null)"
  type        = string
  default     = null
}

variable "task_role_arn" {
  description = "Task role ARN (created automatically if null)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Container Configuration
# -----------------------------------------------------------------------------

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

variable "enable_execute_command" {
  description = "Enable ECS Exec for interactive debugging"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
