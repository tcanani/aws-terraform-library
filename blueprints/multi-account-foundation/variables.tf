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
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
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
# SSO Permission Sets
# -----------------------------------------------------------------------------

variable "enable_sso" {
  description = "Enable SSO permission sets"
  type        = bool
  default     = false
}

variable "sso_instance_arn" {
  description = "ARN of the SSO instance (required if enable_sso is true)"
  type        = string
  default     = null
}

variable "sso_permission_sets" {
  description = "Map of SSO permission sets to create"
  type = map(object({
    description         = optional(string)
    session_duration    = optional(string)
    managed_policy_arns = optional(list(string), [])
    inline_policy       = optional(string)
    account_assignments = optional(list(object({
      account_id     = string
      principal_type = optional(string, "GROUP")
      principal_id   = string
    })), [])
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Security Hub Aggregation
# -----------------------------------------------------------------------------

variable "enable_security_hub_aggregation" {
  description = "Enable Security Hub with organization admin and cross-region aggregation"
  type        = bool
  default     = false
}

variable "security_hub_admin_account_id" {
  description = "AWS account ID to designate as Security Hub admin"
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
