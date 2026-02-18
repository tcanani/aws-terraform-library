# =============================================================================
# ECS Cluster Module - Variables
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
# Cluster Configuration
# -----------------------------------------------------------------------------

variable "container_insights" {
  description = "Enable CloudWatch Container Insights (overrides tier default)"
  type        = bool
  default     = null
}

variable "capacity_providers" {
  description = "List of capacity providers (overrides tier default)"
  type        = list(string)
  default     = null

  validation {
    condition = var.capacity_providers == null || alltrue([
      for cp in coalesce(var.capacity_providers, []) : contains(["FARGATE", "FARGATE_SPOT"], cp)
    ])
    error_message = "capacity_providers must contain only FARGATE and/or FARGATE_SPOT"
  }
}

variable "default_capacity_provider" {
  description = "Default capacity provider for the cluster"
  type        = string
  default     = "FARGATE"

  validation {
    condition     = contains(["FARGATE", "FARGATE_SPOT"], var.default_capacity_provider)
    error_message = "default_capacity_provider must be FARGATE or FARGATE_SPOT"
  }
}

# -----------------------------------------------------------------------------
# Execute Command Logging
# -----------------------------------------------------------------------------

variable "enable_execute_command_logging" {
  description = "Enable execute command audit logging (overrides tier default)"
  type        = bool
  default     = null
}

variable "log_group_name" {
  description = "CloudWatch log group name for execute command audit logs (auto-generated if not provided)"
  type        = string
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
