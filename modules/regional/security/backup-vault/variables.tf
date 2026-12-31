# =============================================================================
# Backup Vault Module - Variables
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
# Encryption
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "ARN of the KMS key for vault encryption (uses AWS managed key if null)"
  type        = string
  default     = null
}

variable "use_custom_kms" {
  description = "Whether to use a custom KMS key (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Vault Lock
# -----------------------------------------------------------------------------

variable "enable_vault_lock" {
  description = "Enable vault lock for immutable backups (overrides tier default)"
  type        = bool
  default     = null
}

variable "min_retention_days" {
  description = "Minimum retention period in days for vault lock (overrides tier default)"
  type        = number
  default     = null
}

variable "max_retention_days" {
  description = "Maximum retention period in days for vault lock (overrides tier default)"
  type        = number
  default     = null
}

variable "changeable_for_days" {
  description = "Turns on compliance mode: after this number of days (3 or more) nobody, not even AWS, can remove the lock. When null, the lock is in governance mode and an administrator can remove it"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Access Policy
# -----------------------------------------------------------------------------

variable "access_policy" {
  description = "JSON string of the vault access policy"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Notifications
# -----------------------------------------------------------------------------

variable "notification_sns_topic_arn" {
  description = "ARN of the SNS topic for vault event notifications"
  type        = string
  default     = null
}

variable "notification_events" {
  description = "List of backup vault events to notify on"
  type        = list(string)
  default     = ["BACKUP_JOB_FAILED", "RESTORE_JOB_FAILED"]
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
