# =============================================================================
# SNS Topic Module - Variables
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
# Topic Configuration
# -----------------------------------------------------------------------------

variable "display_name" {
  description = "Display name for the SNS topic (used in email subscriptions)"
  type        = string
  default     = null
}

variable "fifo_topic" {
  description = "Enable FIFO topic (topic name will be suffixed with .fifo)"
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Enable content-based deduplication for FIFO topics"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "enable_encryption" {
  description = "Enable server-side encryption (overrides tier default)"
  type        = bool
  default     = null
}

variable "kms_master_key_id" {
  description = "KMS key ID for encryption (defaults to alias/aws/sns when encryption is enabled)"
  type        = string
  default     = null
}

variable "create_kms_key" {
  description = "Create a customer managed key for the topic instead of using kms_master_key_id. Needed when other AWS services send messages to an encrypted topic"
  type        = bool
  default     = false

  validation {
    condition     = !var.create_kms_key || var.kms_master_key_id == null
    error_message = "Use either create_kms_key or kms_master_key_id, not both"
  }
}

variable "kms_service_principals" {
  description = "AWS services allowed to use the key created by create_kms_key"
  type        = list(string)
  default     = ["cloudwatch.amazonaws.com", "events.amazonaws.com"]
}

# -----------------------------------------------------------------------------
# Delivery & Policy
# -----------------------------------------------------------------------------

variable "delivery_policy" {
  description = "SNS delivery policy JSON document"
  type        = string
  default     = null
}

variable "policy" {
  description = "SNS topic policy JSON document"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Subscriptions
# -----------------------------------------------------------------------------

variable "subscriptions" {
  description = "List of topic subscriptions"
  type = list(object({
    protocol             = string
    endpoint             = string
    filter_policy        = optional(string)
    raw_message_delivery = optional(bool)
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
