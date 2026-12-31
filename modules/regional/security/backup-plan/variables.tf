# =============================================================================
# Backup Plan Module - Variables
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

variable "vault_name" {
  description = "Name of the AWS Backup vault to store backups in"
  type        = string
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
# Schedule & Lifecycle
# -----------------------------------------------------------------------------

variable "schedule" {
  description = "Backup schedule as an AWS cron expression in UTC (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.schedule == null || startswith(coalesce(var.schedule, "-"), "cron(")
    error_message = "schedule must be a cron() expression: AWS Backup does not document support for rate()"
  }
}

variable "delete_after_days" {
  description = "Number of days after creation to delete the backup (overrides tier default)"
  type        = number
  default     = null
}

variable "cold_storage_after_days" {
  description = "Number of days after creation to move backup to cold storage (overrides tier default)"
  type        = number
  default     = null
}

variable "enable_continuous_backup" {
  description = "Enable continuous backup (point-in-time recovery) for supported resources (overrides tier default)"
  type        = bool
  default     = null
}

variable "start_window_minutes" {
  description = "Minutes after scheduled time before a backup job is canceled"
  type        = number
  default     = 60
}

variable "completion_window_minutes" {
  description = "Minutes after a backup job starts before it must complete"
  type        = number
  default     = 180
}

# -----------------------------------------------------------------------------
# Backup Selections
# -----------------------------------------------------------------------------

variable "selections" {
  description = "List of backup selections defining which resources to back up"
  type = list(object({
    name      = string
    resources = optional(list(string))
    selection_tags = optional(list(object({
      type  = string
      key   = string
      value = string
    })))
  }))
  default = []
}

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

variable "create_iam_role" {
  description = "Create an IAM role for AWS Backup selections"
  type        = bool
  default     = true
}

variable "iam_role_arn" {
  description = "ARN of an existing IAM role for backup selections (used if create_iam_role is false)"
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
