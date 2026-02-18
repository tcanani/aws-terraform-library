# =============================================================================
# Config Rules Module - Variables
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
# Delivery Channel Configuration
# -----------------------------------------------------------------------------

variable "s3_bucket_name" {
  description = "S3 bucket name for AWS Config delivery channel (creates new if null)"
  type        = string
  default     = null
}

variable "create_s3_bucket" {
  description = "Create a new S3 bucket for Config delivery channel"
  type        = bool
  default     = false
}

variable "s3_key_prefix" {
  description = "S3 key prefix for Config delivery"
  type        = string
  default     = "config"
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for Config notifications"
  type        = string
  default     = null
}

variable "delivery_frequency" {
  description = "Delivery frequency for Config snapshots (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition = var.delivery_frequency == null || contains([
      "One_Hour", "Three_Hours", "Six_Hours", "Twelve_Hours", "TwentyFour_Hours"
    ], var.delivery_frequency)
    error_message = "delivery_frequency must be One_Hour, Three_Hours, Six_Hours, Twelve_Hours, or TwentyFour_Hours"
  }
}

# -----------------------------------------------------------------------------
# Recorder Configuration
# -----------------------------------------------------------------------------

variable "recording_all_supported" {
  description = "Record all supported resource types"
  type        = bool
  default     = true
}

variable "include_global_resource_types" {
  description = "Include global resource types in recording"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Managed Rules
# -----------------------------------------------------------------------------

variable "managed_rules" {
  description = "List of AWS Config managed rules (overrides tier defaults if provided)"
  type = list(object({
    name                        = string
    source_identifier           = string
    input_parameters            = optional(string)
    maximum_execution_frequency = optional(string)
  }))
  default = null
}

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

variable "create_iam_role" {
  description = "Create IAM role for AWS Config recorder"
  type        = bool
  default     = true
}

variable "iam_role_arn" {
  description = "Existing IAM role ARN for Config recorder (used when create_iam_role is false)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Organization Rules
# -----------------------------------------------------------------------------

variable "enable_organization_rules" {
  description = "Enable organization-level Config rules"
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
