# =============================================================================
# Messaging Stack Composition - Variables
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
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# SNS Configuration
# -----------------------------------------------------------------------------

variable "create_sns" {
  description = "Create an SNS topic"
  type        = bool
  default     = true
}

variable "sns_subscriptions" {
  description = "List of SNS topic subscriptions"
  type = list(object({
    protocol             = string
    endpoint             = string
    filter_policy        = optional(string)
    raw_message_delivery = optional(bool)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# SQS Configuration
# -----------------------------------------------------------------------------

variable "create_sqs" {
  description = "Create an SQS queue"
  type        = bool
  default     = true
}

variable "sqs_subscribe_to_sns" {
  description = "Auto-subscribe SQS queue to SNS topic (requires both create_sns and create_sqs)"
  type        = bool
  default     = true
}

variable "enable_dlq" {
  description = "Create a dead-letter queue for SQS (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# EventBridge Configuration
# -----------------------------------------------------------------------------

variable "create_eventbridge" {
  description = "Create an EventBridge event bus"
  type        = bool
  default     = false
}

variable "eventbridge_rules" {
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
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
