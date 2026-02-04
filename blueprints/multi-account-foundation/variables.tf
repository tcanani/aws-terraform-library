# =============================================================================
# Multi-Account Foundation Blueprint - Variables
# =============================================================================

# -----------------------------------------------------------------------------
# Required Variables
# -----------------------------------------------------------------------------

variable "name" {
  description = "Organization/company name prefix"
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
    condition     = var.tier == null || contains(["starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Organization
# -----------------------------------------------------------------------------

variable "accounts" {
  description = "Map of accounts to create in the organization"
  type = map(object({
    email             = string
    ou_name           = optional(string)
    close_on_deletion = optional(bool, false)
  }))
  default = {}
}

variable "custom_scps" {
  description = "Custom service control policies"
  type = map(object({
    description = optional(string, "")
    content     = string
    target_ids  = list(string)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Security
# -----------------------------------------------------------------------------

variable "security_account_alias" {
  description = "Account alias for the security account (or management account if standalone)"
  type        = string
  default     = null
}

variable "guardduty_admin_account_id" {
  description = "Account ID for delegated GuardDuty administrator"
  type        = string
  default     = null
}

variable "guardduty_member_account_ids" {
  description = "Map of member account IDs to emails for GuardDuty"
  type        = map(string)
  default     = {}
}

variable "cloudtrail_kms_key_id" {
  description = "KMS key ARN for CloudTrail encryption"
  type        = string
  default     = null
}

variable "ebs_kms_key_id" {
  description = "KMS key ARN for default EBS encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Notifications
# -----------------------------------------------------------------------------

variable "sns_topic_arn" {
  description = "SNS topic ARN for security notifications"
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
