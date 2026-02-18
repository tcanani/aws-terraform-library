# =============================================================================
# Backup Cross-Account Module - Variables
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

variable "source_vault_name" {
  description = "Name of the source backup vault"
  type        = string
}

variable "source_account_id" {
  description = "AWS account ID that owns the source backup vault"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.source_account_id))
    error_message = "source_account_id must be a valid 12-digit AWS account ID"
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
# Destination Vault
# -----------------------------------------------------------------------------

variable "create_destination_vault" {
  description = "Create a destination backup vault in the target account"
  type        = bool
  default     = true
}

variable "destination_vault_arn" {
  description = "ARN of an existing destination vault (used if create_destination_vault is false)"
  type        = string
  default     = null
}

variable "destination_vault_name" {
  description = "Name for the destination vault (auto-generated if null)"
  type        = string
  default     = null
}

variable "destination_kms_key_arn" {
  description = "ARN of the KMS key for destination vault encryption"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Cross-Account Access
# -----------------------------------------------------------------------------

variable "destination_account_ids" {
  description = "List of AWS account IDs allowed to copy backups to this vault"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for id in var.destination_account_ids : can(regex("^[0-9]{12}$", id))])
    error_message = "All destination_account_ids must be valid 12-digit AWS account IDs"
  }
}

# -----------------------------------------------------------------------------
# Schedule & Lifecycle
# -----------------------------------------------------------------------------

variable "schedule" {
  description = "Backup schedule in AWS cron or rate expression"
  type        = string
  default     = "cron(0 5 * * ? *)"
}

variable "destination_delete_after_days" {
  description = "Number of days after creation to delete the destination copy (overrides tier default)"
  type        = number
  default     = null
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
  description = "Create an IAM role for AWS Backup cross-account operations"
  type        = bool
  default     = true
}

variable "iam_role_arn" {
  description = "ARN of an existing IAM role (used if create_iam_role is false)"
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
