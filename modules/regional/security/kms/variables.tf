# =============================================================================
# KMS Module - Variables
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
# Key Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the KMS key"
  type        = string
  default     = null
}

variable "key_usage" {
  description = "Key usage: ENCRYPT_DECRYPT, SIGN_VERIFY, or GENERATE_VERIFY_MAC"
  type        = string
  default     = "ENCRYPT_DECRYPT"

  validation {
    condition     = contains(["ENCRYPT_DECRYPT", "SIGN_VERIFY", "GENERATE_VERIFY_MAC"], var.key_usage)
    error_message = "key_usage must be one of: ENCRYPT_DECRYPT, SIGN_VERIFY, GENERATE_VERIFY_MAC"
  }
}

variable "key_spec" {
  description = "Key spec for cryptographic operations"
  type        = string
  default     = "SYMMETRIC_DEFAULT"

  validation {
    condition = contains([
      "SYMMETRIC_DEFAULT",
      "RSA_2048", "RSA_3072", "RSA_4096",
      "ECC_NIST_P256", "ECC_NIST_P384", "ECC_NIST_P521", "ECC_SECG_P256K1",
      "HMAC_224", "HMAC_256", "HMAC_384", "HMAC_512"
    ], var.key_spec)
    error_message = "key_spec must be a valid KMS key spec"
  }
}

variable "enable_key_rotation" {
  description = "Enable automatic key rotation (overrides tier default)"
  type        = bool
  default     = null
}

variable "rotation_period_in_days" {
  description = "Key rotation period in days (90-2560)"
  type        = number
  default     = 365

  validation {
    condition     = var.rotation_period_in_days >= 90 && var.rotation_period_in_days <= 2560
    error_message = "rotation_period_in_days must be between 90 and 2560"
  }
}

variable "deletion_window_in_days" {
  description = "Waiting period before key deletion (7-30 days, overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.deletion_window_in_days == null || (var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30)
    error_message = "deletion_window_in_days must be between 7 and 30"
  }
}

variable "is_enabled" {
  description = "Whether the key is enabled"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Multi-Region
# -----------------------------------------------------------------------------

variable "multi_region" {
  description = "Create a multi-region primary key (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Alias
# -----------------------------------------------------------------------------

variable "create_alias" {
  description = "Create an alias for the key"
  type        = bool
  default     = true
}

variable "alias_name" {
  description = "Alias name (without alias/ prefix, auto-generated if not provided)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Key Policy
# -----------------------------------------------------------------------------

variable "key_policy" {
  description = "Custom key policy JSON (uses default policy if not provided)"
  type        = string
  default     = null
}

variable "enable_default_policy" {
  description = "Enable default key policy allowing root account full access"
  type        = bool
  default     = true
}

variable "key_administrators" {
  description = "List of IAM ARNs that can administer the key"
  type        = list(string)
  default     = []
}

variable "key_users" {
  description = "List of IAM ARNs that can use the key for cryptographic operations"
  type        = list(string)
  default     = []
}

variable "key_service_users" {
  description = "List of AWS service principals that can use the key (e.g., logs.region.amazonaws.com)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Grants
# -----------------------------------------------------------------------------

variable "grants" {
  description = "List of grants to create for the key"
  type = list(object({
    name              = string
    grantee_principal = string
    operations        = list(string)
    constraints = optional(object({
      encryption_context_equals = optional(map(string))
      encryption_context_subset = optional(map(string))
    }))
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
