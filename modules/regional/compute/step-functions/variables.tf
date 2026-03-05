# =============================================================================
# Step Functions Module - Variables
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

variable "definition" {
  description = "State machine definition in Amazon States Language (JSON string). Use jsonencode() or file()."
  type        = string
}

# -----------------------------------------------------------------------------
# Tier Configuration
# -----------------------------------------------------------------------------

variable "tier" {
  description = "Preset tier (basic/starter/standard/enterprise) or null for custom"
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# State Machine Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the state machine"
  type        = string
  default     = null
}

variable "type" {
  description = "State machine type: STANDARD or EXPRESS (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.type == null || contains(["STANDARD", "EXPRESS"], var.type)
    error_message = "type must be one of: STANDARD, EXPRESS"
  }
}

variable "publish" {
  description = "Whether to publish a version of the state machine"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# IAM Configuration
# -----------------------------------------------------------------------------

variable "execution_role_arn" {
  description = "ARN of an existing IAM execution role (creates one if null)"
  type        = string
  default     = null
}

variable "additional_policy_arns" {
  description = "List of IAM policy ARNs to attach to the execution role (only when role is created by module)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "logging_level" {
  description = "Logging level: ALL, ERROR, FATAL, or OFF (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.logging_level == null || contains(["ALL", "ERROR", "FATAL", "OFF"], var.logging_level)
    error_message = "logging_level must be one of: ALL, ERROR, FATAL, OFF"
  }
}

variable "include_execution_data" {
  description = "Whether to include execution data in logs (overrides tier default)"
  type        = bool
  default     = null
}

variable "log_retention_days" {
  description = "CloudWatch log group retention in days (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.log_retention_days == null || contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.log_retention_days)
    error_message = "log_retention_days must be a valid CloudWatch log retention value"
  }
}

# -----------------------------------------------------------------------------
# Tracing
# -----------------------------------------------------------------------------

variable "tracing_enabled" {
  description = "Enable X-Ray tracing (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for state machine encryption"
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
