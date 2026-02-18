# =============================================================================
# Security Hub Module - Variables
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
# Standards Configuration
# -----------------------------------------------------------------------------

variable "standards" {
  description = "List of security standard ARN suffixes to enable (overrides tier defaults if provided)"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# Finding Aggregator (Cross-Region)
# -----------------------------------------------------------------------------

variable "enable_finding_aggregator" {
  description = "Enable cross-region finding aggregation (overrides tier default)"
  type        = bool
  default     = null
}

variable "aggregator_linking_mode" {
  description = "Finding aggregator linking mode: ALL_REGIONS, ALL_REGIONS_EXCEPT_SPECIFIED, or SPECIFIED_REGIONS"
  type        = string
  default     = "ALL_REGIONS"

  validation {
    condition     = contains(["ALL_REGIONS", "ALL_REGIONS_EXCEPT_SPECIFIED", "SPECIFIED_REGIONS"], var.aggregator_linking_mode)
    error_message = "aggregator_linking_mode must be ALL_REGIONS, ALL_REGIONS_EXCEPT_SPECIFIED, or SPECIFIED_REGIONS"
  }
}

variable "aggregator_specified_regions" {
  description = "List of regions for finding aggregator (used with ALL_REGIONS_EXCEPT_SPECIFIED or SPECIFIED_REGIONS)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Organization Configuration
# -----------------------------------------------------------------------------

variable "enable_organization_admin" {
  description = "Enable organization admin account delegation"
  type        = bool
  default     = false
}

variable "admin_account_id" {
  description = "AWS account ID to designate as Security Hub admin"
  type        = string
  default     = null
}

variable "auto_enable_new_accounts" {
  description = "Auto-enable Security Hub for new organization accounts"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
