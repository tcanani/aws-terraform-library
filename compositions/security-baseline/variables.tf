# =============================================================================
# Security Baseline Composition - Variables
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
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Account Baseline
# -----------------------------------------------------------------------------

variable "account_alias" {
  description = "AWS account alias for IAM sign-in URL"
  type        = string
  default     = null
}

variable "ebs_kms_key_id" {
  description = "KMS key ARN for default EBS encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# GuardDuty
# -----------------------------------------------------------------------------

variable "create_guardduty" {
  description = "Enable GuardDuty"
  type        = bool
  default     = true
}

variable "guardduty_is_org_admin" {
  description = "Register as GuardDuty organization admin"
  type        = bool
  default     = false
}

variable "guardduty_admin_account_id" {
  description = "Account ID for GuardDuty delegated admin"
  type        = string
  default     = null
}

variable "guardduty_member_account_ids" {
  description = "Map of member account IDs to emails for GuardDuty"
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# CloudTrail
# -----------------------------------------------------------------------------

variable "create_cloudtrail" {
  description = "Enable CloudTrail"
  type        = bool
  default     = true
}

variable "cloudtrail_is_org_trail" {
  description = "Create organization-wide trail"
  type        = bool
  default     = false
}

variable "cloudtrail_s3_bucket_name" {
  description = "Existing S3 bucket for CloudTrail (creates new if null)"
  type        = string
  default     = null
}

variable "cloudtrail_kms_key_id" {
  description = "KMS key ARN for CloudTrail encryption"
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
# Security Hub
# -----------------------------------------------------------------------------

variable "enable_security_hub" {
  description = "Enable AWS Security Hub"
  type        = bool
  default     = false
}

variable "security_hub_standards" {
  description = "List of Security Hub standard ARN suffixes to enable"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# AWS Config Rules
# -----------------------------------------------------------------------------

variable "enable_config_rules" {
  description = "Enable AWS Config with managed rules"
  type        = bool
  default     = false
}

variable "config_s3_bucket_name" {
  description = "S3 bucket name for AWS Config delivery channel (required if enable_config_rules is true)"
  type        = string
  default     = null
}

variable "config_managed_rules" {
  description = "List of AWS Config managed rules"
  type = list(object({
    name                        = string
    source_identifier           = string
    input_parameters            = optional(string)
    maximum_execution_frequency = optional(string)
  }))
  default = null
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
