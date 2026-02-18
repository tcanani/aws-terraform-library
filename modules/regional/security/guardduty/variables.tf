# =============================================================================
# GuardDuty Module - Variables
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
# GuardDuty Configuration
# -----------------------------------------------------------------------------

variable "enable_s3_protection" {
  description = "Enable S3 data event monitoring"
  type        = bool
  default     = null
}

variable "enable_malware_protection" {
  description = "Enable EBS malware scanning"
  type        = bool
  default     = null
}

variable "enable_runtime_monitoring" {
  description = "Enable runtime monitoring for EC2 instances"
  type        = bool
  default     = null
}

variable "enable_eks_runtime_monitoring" {
  description = "Enable EKS runtime monitoring (requires enable_runtime_monitoring)"
  type        = bool
  default     = null
}

variable "enable_lambda_protection" {
  description = "Enable Lambda function network activity monitoring"
  type        = bool
  default     = null
}

variable "finding_publishing_frequency" {
  description = "Frequency of finding notifications: FIFTEEN_MINUTES, ONE_HOUR, SIX_HOURS"
  type        = string
  default     = null

  validation {
    condition     = var.finding_publishing_frequency == null || contains(["FIFTEEN_MINUTES", "ONE_HOUR", "SIX_HOURS"], var.finding_publishing_frequency)
    error_message = "Must be FIFTEEN_MINUTES, ONE_HOUR, or SIX_HOURS"
  }
}

# -----------------------------------------------------------------------------
# Organization Integration
# -----------------------------------------------------------------------------

variable "is_organization_admin" {
  description = "Register this account as the GuardDuty delegated administrator"
  type        = bool
  default     = false
}

variable "admin_account_id" {
  description = "Account ID to designate as GuardDuty delegated administrator"
  type        = string
  default     = null
}

variable "member_account_ids" {
  description = "Map of member account IDs to their email addresses"
  type        = map(string)
  default     = {}
}

variable "auto_enable_members" {
  description = "Automatically enable GuardDuty for new organization members"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# SNS Notification
# -----------------------------------------------------------------------------

variable "sns_topic_arn" {
  description = "SNS topic ARN for GuardDuty finding notifications"
  type        = string
  default     = null
}

variable "notification_severity_filter" {
  description = "Minimum severity for SNS notifications: LOW, MEDIUM, HIGH"
  type        = string
  default     = "MEDIUM"

  validation {
    condition     = contains(["LOW", "MEDIUM", "HIGH"], var.notification_severity_filter)
    error_message = "Must be LOW, MEDIUM, or HIGH"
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
