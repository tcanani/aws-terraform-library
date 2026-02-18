# =============================================================================
# Secrets Manager Module - Variables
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
# Secret Configuration
# -----------------------------------------------------------------------------

variable "secret_suffix" {
  description = "Optional suffix for secret name (secret name will be: name/environment/suffix)"
  type        = string
  default     = null
}

variable "description" {
  description = "Description of the secret"
  type        = string
  default     = null
}

variable "secret_string" {
  description = "Secret value as string (mutually exclusive with secret_binary and generate_password)"
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_binary" {
  description = "Secret value as binary (mutually exclusive with secret_string and generate_password)"
  type        = string
  default     = null
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Password Generation
# -----------------------------------------------------------------------------

variable "generate_password" {
  description = "Generate a random password as the secret value"
  type        = bool
  default     = false
}

variable "password_length" {
  description = "Length of generated password"
  type        = number
  default     = 32
}

variable "password_special" {
  description = "Include special characters in generated password"
  type        = bool
  default     = true
}

variable "password_override_special" {
  description = "Supply your own list of special characters for generated password"
  type        = string
  default     = "!@#$%&*()-_=+[]{}<>:?"
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "kms_key_id" {
  description = "KMS key ID for encryption (default uses AWS managed key)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Recovery
# -----------------------------------------------------------------------------

variable "recovery_window_in_days" {
  description = "Number of days that AWS Secrets Manager waits before deleting the secret (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.recovery_window_in_days == null || (var.recovery_window_in_days >= 0 && var.recovery_window_in_days <= 30)
    error_message = "Recovery window must be between 0 and 30 days"
  }
}

variable "force_overwrite_replica_secret" {
  description = "Force overwriting a secret with the same name in the destination region during replication"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Rotation
# -----------------------------------------------------------------------------

variable "rotation_enabled" {
  description = "Enable automatic rotation (overrides tier default)"
  type        = bool
  default     = null
}

variable "rotation_lambda_arn" {
  description = "ARN of the Lambda function for rotation"
  type        = string
  default     = null
}

variable "rotation_days" {
  description = "Number of days between automatic rotations (overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Replication
# -----------------------------------------------------------------------------

variable "replica_regions" {
  description = "List of regions to replicate the secret to (overrides tier default)"
  type = list(object({
    region     = string
    kms_key_id = optional(string)
  }))
  default = null
}

# -----------------------------------------------------------------------------
# Resource Policy
# -----------------------------------------------------------------------------

variable "policy" {
  description = "Resource policy JSON document"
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
