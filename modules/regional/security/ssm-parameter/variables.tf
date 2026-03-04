# =============================================================================
# SSM Parameter Module - Variables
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

variable "parameter_name" {
  description = "The full parameter path in Parameter Store (e.g., /app/config/db_host)"
  type        = string
}

variable "value" {
  description = "The value of the parameter"
  type        = string
  sensitive   = true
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
# Parameter Configuration
# -----------------------------------------------------------------------------

variable "type" {
  description = "Parameter type: String, StringList, or SecureString (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.type == null || contains(["String", "StringList", "SecureString"], var.type)
    error_message = "Type must be one of: String, StringList, SecureString"
  }
}

variable "ssm_tier" {
  description = "SSM parameter tier: Standard, Advanced, or Intelligent-Tiering (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.ssm_tier == null || contains(["Standard", "Advanced", "Intelligent-Tiering"], var.ssm_tier)
    error_message = "ssm_tier must be one of: Standard, Advanced, Intelligent-Tiering"
  }
}

variable "kms_key_id" {
  description = "KMS key ID or ARN for SecureString encryption (overrides tier default)"
  type        = string
  default     = null
}

variable "description" {
  description = "Description of the parameter"
  type        = string
  default     = null
}

variable "allowed_pattern" {
  description = "Regex pattern for validating the parameter value"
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
