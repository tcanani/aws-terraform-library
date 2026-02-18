# =============================================================================
# CloudTrail Module - Variables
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
# S3 Configuration
# -----------------------------------------------------------------------------

variable "s3_bucket_name" {
  description = "S3 bucket name for CloudTrail logs (created if create_s3_bucket is true)"
  type        = string
  default     = null
}

variable "create_s3_bucket" {
  description = "Create a new S3 bucket for CloudTrail logs"
  type        = bool
  default     = true
}

variable "s3_key_prefix" {
  description = "S3 key prefix for CloudTrail logs"
  type        = string
  default     = "cloudtrail"
}

variable "s3_kms_key_id" {
  description = "KMS key ARN for encrypting CloudTrail logs in S3"
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Number of days to retain CloudTrail logs in S3"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# CloudWatch Logs Integration
# -----------------------------------------------------------------------------

variable "enable_cloudwatch_logs" {
  description = "Send CloudTrail events to CloudWatch Logs"
  type        = bool
  default     = null
}

variable "cloudwatch_log_group_name" {
  description = "CloudWatch log group name (auto-generated if null)"
  type        = string
  default     = null
}

variable "cloudwatch_log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Trail Configuration
# -----------------------------------------------------------------------------

variable "is_multi_region" {
  description = "Enable multi-region trail"
  type        = bool
  default     = null
}

variable "is_organization_trail" {
  description = "Enable organization-wide trail (requires Organizations)"
  type        = bool
  default     = false
}

variable "enable_log_file_validation" {
  description = "Enable log file integrity validation"
  type        = bool
  default     = true
}

variable "include_global_service_events" {
  description = "Include global service events (IAM, STS)"
  type        = bool
  default     = true
}

variable "enable_s3_data_events" {
  description = "Enable S3 data event logging"
  type        = bool
  default     = null
}

variable "enable_lambda_data_events" {
  description = "Enable Lambda invocation event logging"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Insight Events
# -----------------------------------------------------------------------------

variable "enable_insight_selectors" {
  description = "Enable CloudTrail Insights"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# SNS Notification
# -----------------------------------------------------------------------------

variable "sns_topic_arn" {
  description = "SNS topic ARN for CloudTrail notifications"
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
