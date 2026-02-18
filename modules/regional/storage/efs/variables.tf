# =============================================================================
# EFS Module - Variables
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
# File System Configuration
# -----------------------------------------------------------------------------

variable "performance_mode" {
  description = "EFS performance mode: generalPurpose or maxIO (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.performance_mode == null || contains(["generalPurpose", "maxIO"], var.performance_mode)
    error_message = "performance_mode must be generalPurpose or maxIO"
  }
}

variable "throughput_mode" {
  description = "EFS throughput mode: bursting, provisioned, or elastic (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.throughput_mode == null || contains(["bursting", "provisioned", "elastic"], var.throughput_mode)
    error_message = "throughput_mode must be bursting, provisioned, or elastic"
  }
}

variable "provisioned_throughput_in_mibps" {
  description = "Provisioned throughput in MiB/s (only for provisioned throughput mode)"
  type        = number
  default     = null

  validation {
    condition     = var.provisioned_throughput_in_mibps == null || (var.provisioned_throughput_in_mibps >= 1 && var.provisioned_throughput_in_mibps <= 3414)
    error_message = "provisioned_throughput_in_mibps must be between 1 and 3414"
  }
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "encrypted" {
  description = "Enable encryption at rest"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ARN for encryption (uses AWS managed key if not provided)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "vpc_id" {
  description = "VPC ID for mount target security group"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for mount targets"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) > 0
    error_message = "At least one subnet ID must be provided"
  }
}

variable "allowed_security_group_ids" {
  description = "List of security group IDs allowed to access EFS"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Backup
# -----------------------------------------------------------------------------

variable "enable_backup" {
  description = "Enable AWS Backup for EFS (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Lifecycle Policies
# -----------------------------------------------------------------------------

variable "lifecycle_policy_transition_to_ia" {
  description = "Transition to Infrequent Access storage class (overrides tier default, e.g. AFTER_30_DAYS)"
  type        = string
  default     = null

  validation {
    condition = var.lifecycle_policy_transition_to_ia == null || contains([
      "AFTER_1_DAY", "AFTER_7_DAYS", "AFTER_14_DAYS", "AFTER_30_DAYS",
      "AFTER_60_DAYS", "AFTER_90_DAYS"
    ], var.lifecycle_policy_transition_to_ia)
    error_message = "lifecycle_policy_transition_to_ia must be a valid EFS lifecycle policy value"
  }
}

variable "lifecycle_policy_transition_to_primary" {
  description = "Transition back to primary storage class (overrides tier default, e.g. AFTER_1_ACCESS)"
  type        = string
  default     = null

  validation {
    condition     = var.lifecycle_policy_transition_to_primary == null || var.lifecycle_policy_transition_to_primary == "AFTER_1_ACCESS"
    error_message = "lifecycle_policy_transition_to_primary must be AFTER_1_ACCESS or null"
  }
}

# -----------------------------------------------------------------------------
# Access Points
# -----------------------------------------------------------------------------

variable "access_points" {
  description = "Map of access points to create"
  type = map(object({
    posix_user = optional(object({
      uid            = number
      gid            = number
      secondary_gids = optional(list(number), [])
    }))
    root_directory = optional(object({
      path = string
      creation_info = optional(object({
        owner_uid   = number
        owner_gid   = number
        permissions = string
      }))
    }))
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
