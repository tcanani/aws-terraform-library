# =============================================================================
# SSO Permission Set Module - Variables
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
# SSO Instance
# -----------------------------------------------------------------------------

variable "instance_arn" {
  description = "ARN of the SSO instance"
  type        = string
}

# -----------------------------------------------------------------------------
# Permission Set Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the permission set"
  type        = string
  default     = null
}

variable "session_duration" {
  description = "Session duration in ISO-8601 format (overrides tier default, e.g. PT1H, PT4H, PT8H)"
  type        = string
  default     = null

  validation {
    condition     = var.session_duration == null || can(regex("^PT\\d+[HM]$", var.session_duration))
    error_message = "session_duration must be in ISO-8601 duration format (e.g. PT1H, PT4H, PT8H)"
  }
}

variable "relay_state" {
  description = "Relay state URL for the permission set"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Policies
# -----------------------------------------------------------------------------

variable "managed_policy_arns" {
  description = "List of AWS managed policy ARNs to attach"
  type        = list(string)
  default     = []
}

variable "inline_policy" {
  description = "Inline policy JSON document"
  type        = string
  default     = null
}

variable "customer_managed_policy_references" {
  description = "List of customer managed policy references"
  type = list(object({
    name = string
    path = optional(string, "/")
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Permissions Boundary
# -----------------------------------------------------------------------------

variable "permissions_boundary" {
  description = "Permissions boundary configuration"
  type = object({
    managed_policy_arn = optional(string)
    customer_managed_policy_reference = optional(object({
      name = string
      path = optional(string, "/")
    }))
  })
  default = null
}

# -----------------------------------------------------------------------------
# Account Assignments
# -----------------------------------------------------------------------------

variable "account_assignments" {
  description = "List of account assignments for this permission set"
  type = list(object({
    account_id     = string
    principal_type = optional(string, "GROUP")
    principal_id   = string
  }))
  default = []

  validation {
    condition     = alltrue([for a in var.account_assignments : contains(["GROUP", "USER"], a.principal_type)])
    error_message = "principal_type must be GROUP or USER"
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
