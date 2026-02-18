# =============================================================================
# EventBridge Module - Variables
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
# Event Bus Configuration
# -----------------------------------------------------------------------------

variable "create_custom_bus" {
  description = "Create a custom event bus instead of using the default (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Rules & Targets
# -----------------------------------------------------------------------------

variable "rules" {
  description = "Map of EventBridge rules with their targets"
  type = map(object({
    description         = optional(string)
    event_pattern       = optional(string)
    schedule_expression = optional(string)
    state               = optional(string, "ENABLED")
    targets = list(object({
      arn        = string
      input      = optional(string)
      input_path = optional(string)
      role_arn   = optional(string)
    }))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Cross-Account Access
# -----------------------------------------------------------------------------

variable "enable_cross_account" {
  description = "Enable cross-account access to the event bus (overrides tier default)"
  type        = bool
  default     = null
}

variable "cross_account_ids" {
  description = "List of AWS account IDs allowed to put events on the bus"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
