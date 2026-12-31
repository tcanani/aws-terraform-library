# =============================================================================
# Backup Stack Composition - Variables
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
# Vault Configuration
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for vault encryption (uses AWS managed key if null)"
  type        = string
  default     = null
}

variable "vault_lock_enabled" {
  description = "Enable vault lock for immutable backups"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Plan Configuration
# -----------------------------------------------------------------------------

variable "schedule" {
  description = "Backup schedule in AWS cron or rate expression (overrides tier default)"
  type        = string
  default     = null
}

variable "delete_after_days" {
  description = "Number of days after creation to delete the backup (overrides tier default)"
  type        = number
  default     = null
}

variable "selections" {
  description = "List of backup selections defining which resources to back up"
  type = list(object({
    name      = string
    resources = optional(list(string), [])
    selection_tags = optional(list(object({
      type  = string
      key   = string
      value = string
    })), [])
  }))
  default = []
}

variable "create_iam_role" {
  description = "Create an IAM role for AWS Backup operations"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Cross-Region Configuration
# -----------------------------------------------------------------------------

variable "enable_cross_region" {
  description = "Enable cross-region backup copy"
  type        = bool
  default     = false
}

variable "destination_region" {
  description = "Region of the vault that receives the copies. Required with enable_cross_region, unless destination_vault_arn is given"
  type        = string
  default     = null

  validation {
    condition     = !var.enable_cross_region || var.destination_region != null || var.destination_vault_arn != null
    error_message = "enable_cross_region needs destination_region or destination_vault_arn, or the copy would stay in the same region"
  }
}

variable "destination_vault_arn" {
  description = "ARN of an existing destination vault (creates new if null)"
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
