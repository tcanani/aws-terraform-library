# =============================================================================
# AWS Organizations Module - Variables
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
# Organization Configuration
# -----------------------------------------------------------------------------

variable "feature_set" {
  description = "Feature set for the organization: ALL or CONSOLIDATED_BILLING"
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ALL", "CONSOLIDATED_BILLING"], var.feature_set)
    error_message = "Feature set must be ALL or CONSOLIDATED_BILLING"
  }
}

variable "aws_service_access_principals" {
  description = "List of AWS service principals to enable integration with Organizations"
  type        = list(string)
  default     = null
}

variable "enabled_policy_types" {
  description = "List of policy types to enable: SERVICE_CONTROL_POLICY, TAG_POLICY, BACKUP_POLICY, AISERVICES_OPT_OUT_POLICY"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# Organizational Units
# -----------------------------------------------------------------------------

variable "organizational_units" {
  description = "Map of organizational units to create under root"
  type = map(object({
    parent_name = optional(string) # null = root, otherwise name of parent OU
  }))
  default = null
}

# -----------------------------------------------------------------------------
# Accounts
# -----------------------------------------------------------------------------

variable "accounts" {
  description = "Map of accounts to create"
  type = map(object({
    email                      = string
    ou_name                    = optional(string) # OU to place this account in
    iam_user_access_to_billing = optional(string, "ALLOW")
    close_on_deletion          = optional(bool, false)
    role_name                  = optional(string) # Default: OrganizationAccountAccessRole
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Service Control Policies
# -----------------------------------------------------------------------------

variable "service_control_policies" {
  description = "Map of SCPs to create and attach"
  type = map(object({
    description = optional(string, "")
    content     = string # JSON policy document
    target_ids  = list(string)
  }))
  default = {}
}

variable "create_deny_leave_org_scp" {
  description = "Create SCP that prevents accounts from leaving the organization"
  type        = bool
  default     = true
}

variable "create_deny_root_access_scp" {
  description = "Create SCP that denies root user access in member accounts"
  type        = bool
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
