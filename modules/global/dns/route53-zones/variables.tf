# =============================================================================
# Route 53 Zones Module - Variables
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
# Public Zones
# -----------------------------------------------------------------------------

variable "public_zones" {
  description = "Map of public hosted zones to create. Key is the domain name."
  type = map(object({
    comment = optional(string)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Private Zones
# -----------------------------------------------------------------------------

variable "private_zones" {
  description = "Map of private hosted zones to create. Key is the domain name."
  type = map(object({
    comment = optional(string)
    vpc_ids = list(string)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Query Logging
# -----------------------------------------------------------------------------

variable "enable_query_logging" {
  description = "Enable Route 53 query logging to CloudWatch Logs (tier-resolved)"
  type        = bool
  default     = null
}

variable "query_log_retention_days" {
  description = "CloudWatch Logs retention in days for query logs (tier-resolved)"
  type        = number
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
