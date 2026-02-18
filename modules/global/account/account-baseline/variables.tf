# =============================================================================
# Account Baseline Module - Variables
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
# Account Alias
# -----------------------------------------------------------------------------

variable "account_alias" {
  description = "AWS account alias for IAM sign-in URL"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# IAM Password Policy
# -----------------------------------------------------------------------------

variable "create_password_policy" {
  description = "Create IAM password policy"
  type        = bool
  default     = true
}

variable "password_min_length" {
  description = "Minimum password length"
  type        = number
  default     = null
}

variable "password_require_uppercase" {
  description = "Require uppercase letters"
  type        = bool
  default     = true
}

variable "password_require_lowercase" {
  description = "Require lowercase letters"
  type        = bool
  default     = true
}

variable "password_require_numbers" {
  description = "Require numbers"
  type        = bool
  default     = true
}

variable "password_require_symbols" {
  description = "Require symbols"
  type        = bool
  default     = true
}

variable "password_max_age" {
  description = "Maximum password age in days (0 = never expires)"
  type        = number
  default     = null
}

variable "password_reuse_prevention" {
  description = "Number of previous passwords to prevent reuse"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Default EBS Encryption
# -----------------------------------------------------------------------------

variable "enable_ebs_encryption" {
  description = "Enable default EBS encryption"
  type        = bool
  default     = true
}

variable "ebs_kms_key_id" {
  description = "KMS key ID for default EBS encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# S3 Account-Level Public Access Block
# -----------------------------------------------------------------------------

variable "enable_s3_public_access_block" {
  description = "Enable S3 account-level public access block"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# IMDSv2
# -----------------------------------------------------------------------------

variable "enforce_imdsv2" {
  description = "Set account-level default to require IMDSv2 for new EC2 instances"
  type        = bool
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
