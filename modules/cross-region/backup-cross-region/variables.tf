# =============================================================================
# Backup Cross-Region Module - Variables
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

variable "destination_region" {
  description = "Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source"
  type        = string
  default     = null
}

variable "create_destination_vault" {
  description = "Create a destination backup vault in the target region"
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
# Schedule & Lifecycle
# -----------------------------------------------------------------------------

variable "schedule" {
  description = "Backup schedule in AWS cron or rate expression"
  type        = string
  default     = "cron(0 5 * * ? *)"
}

variable "source_delete_after_days" {
  description = "Number of days after creation to delete the source backup"
  type        = number
  default     = 90
}

variable "destination_delete_after_days" {
  description = "Number of days after creation to delete the destination copy (overrides tier default)"
  type        = number
  default     = null
}

variable "destination_cold_storage_after_days" {
  description = "Number of days after creation to move destination copy to cold storage (overrides tier default)"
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
  description = "Create an IAM role for AWS Backup operations"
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
