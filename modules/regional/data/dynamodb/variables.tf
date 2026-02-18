# =============================================================================
# DynamoDB Module - Variables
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

variable "hash_key" {
  description = "Partition key attribute name"
  type        = string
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
# Key Schema
# -----------------------------------------------------------------------------

variable "hash_key_type" {
  description = "Partition key attribute type: S (String), N (Number), B (Binary)"
  type        = string
  default     = "S"

  validation {
    condition     = contains(["S", "N", "B"], var.hash_key_type)
    error_message = "hash_key_type must be one of: S, N, B"
  }
}

variable "range_key" {
  description = "Sort key attribute name (optional)"
  type        = string
  default     = null
}

variable "range_key_type" {
  description = "Sort key attribute type: S (String), N (Number), B (Binary)"
  type        = string
  default     = "S"

  validation {
    condition     = contains(["S", "N", "B"], var.range_key_type)
    error_message = "range_key_type must be one of: S, N, B"
  }
}

# -----------------------------------------------------------------------------
# Capacity Configuration
# -----------------------------------------------------------------------------

variable "billing_mode" {
  description = "Billing mode: PAY_PER_REQUEST or PROVISIONED (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.billing_mode == null || contains(["PAY_PER_REQUEST", "PROVISIONED"], var.billing_mode)
    error_message = "billing_mode must be one of: PAY_PER_REQUEST, PROVISIONED"
  }
}

variable "read_capacity" {
  description = "Read capacity units (required for PROVISIONED mode)"
  type        = number
  default     = null
}

variable "write_capacity" {
  description = "Write capacity units (required for PROVISIONED mode)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Backup & Recovery
# -----------------------------------------------------------------------------

variable "enable_pitr" {
  description = "Enable point-in-time recovery (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "enable_encryption" {
  description = "Enable server-side encryption (overrides tier default)"
  type        = bool
  default     = null
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption (null uses AWS owned key)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Auto Scaling
# -----------------------------------------------------------------------------

variable "enable_autoscaling" {
  description = "Enable auto scaling for read/write capacity (overrides tier default)"
  type        = bool
  default     = null
}

variable "autoscaling_min_read" {
  description = "Minimum read capacity for auto scaling (overrides tier default)"
  type        = number
  default     = null
}

variable "autoscaling_max_read" {
  description = "Maximum read capacity for auto scaling (overrides tier default)"
  type        = number
  default     = null
}

variable "autoscaling_min_write" {
  description = "Minimum write capacity for auto scaling (overrides tier default)"
  type        = number
  default     = null
}

variable "autoscaling_max_write" {
  description = "Maximum write capacity for auto scaling (overrides tier default)"
  type        = number
  default     = null
}

variable "autoscaling_target_value" {
  description = "Target utilization percentage for auto scaling"
  type        = number
  default     = 70

  validation {
    condition     = var.autoscaling_target_value >= 20 && var.autoscaling_target_value <= 90
    error_message = "autoscaling_target_value must be between 20 and 90"
  }
}

# -----------------------------------------------------------------------------
# Secondary Indexes
# -----------------------------------------------------------------------------

variable "global_secondary_indexes" {
  description = "List of global secondary indexes"
  type = list(object({
    name               = string
    hash_key           = string
    hash_key_type      = optional(string, "S")
    range_key          = optional(string)
    range_key_type     = optional(string, "S")
    projection_type    = optional(string, "ALL")
    non_key_attributes = optional(list(string), [])
  }))
  default = []
}

variable "local_secondary_indexes" {
  description = "List of local secondary indexes"
  type = list(object({
    name               = string
    range_key          = string
    range_key_type     = optional(string, "S")
    projection_type    = optional(string, "ALL")
    non_key_attributes = optional(list(string), [])
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Global Tables (Enterprise)
# -----------------------------------------------------------------------------

variable "replicas" {
  description = "List of region names for global table replicas (enterprise)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Additional Attributes
# -----------------------------------------------------------------------------

variable "additional_attributes" {
  description = "Additional attribute definitions (for GSI/LSI keys not in hash/range)"
  type = list(object({
    name = string
    type = string
  }))
  default = []
}

# -----------------------------------------------------------------------------
# TTL
# -----------------------------------------------------------------------------

variable "ttl_attribute" {
  description = "Attribute name for TTL (optional)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Streams
# -----------------------------------------------------------------------------

variable "stream_enabled" {
  description = "Enable DynamoDB Streams"
  type        = bool
  default     = false
}

variable "stream_view_type" {
  description = "Stream view type when streams are enabled"
  type        = string
  default     = "NEW_AND_OLD_IMAGES"

  validation {
    condition     = contains(["KEYS_ONLY", "NEW_IMAGE", "OLD_IMAGE", "NEW_AND_OLD_IMAGES"], var.stream_view_type)
    error_message = "stream_view_type must be one of: KEYS_ONLY, NEW_IMAGE, OLD_IMAGE, NEW_AND_OLD_IMAGES"
  }
}

# -----------------------------------------------------------------------------
# Table Class
# -----------------------------------------------------------------------------

variable "table_class" {
  description = "DynamoDB table class: STANDARD or STANDARD_INFREQUENT_ACCESS"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "STANDARD_INFREQUENT_ACCESS"], var.table_class)
    error_message = "table_class must be one of: STANDARD, STANDARD_INFREQUENT_ACCESS"
  }
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
