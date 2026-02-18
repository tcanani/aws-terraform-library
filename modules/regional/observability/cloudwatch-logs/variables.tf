# =============================================================================
# CloudWatch Logs Module - Variables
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
# Log Group Configuration
# -----------------------------------------------------------------------------

variable "log_groups" {
  description = "Map of log groups to create"
  type = map(object({
    name_suffix       = optional(string)      # Suffix to add to base name
    retention_in_days = optional(number)      # Overrides tier default
    kms_key_id        = optional(string)      # KMS key for encryption
    skip_destroy      = optional(bool, false) # Protect from accidental deletion
    tags              = optional(map(string), {})
  }))
  default = {
    application = {}
  }
}

variable "retention_in_days" {
  description = "Default log retention in days (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition = var.retention_in_days == null || contains([
      0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653
    ], var.retention_in_days)
    error_message = "Retention must be a valid CloudWatch Logs retention period"
  }
}

# -----------------------------------------------------------------------------
# Encryption
# -----------------------------------------------------------------------------

variable "kms_key_id" {
  description = "Default KMS key ID for encryption (applied to all log groups)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Metric Filters
# -----------------------------------------------------------------------------

variable "metric_filters" {
  description = "Metric filters to create across log groups"
  type = map(object({
    log_group_key    = string # Key from log_groups map
    pattern          = string
    metric_namespace = string
    metric_name      = string
    metric_value     = optional(string, "1")
    default_value    = optional(string)
    dimensions       = optional(map(string), {})
    unit             = optional(string)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Subscription Filters
# -----------------------------------------------------------------------------

variable "subscription_filters" {
  description = "Subscription filters for log streaming"
  type = map(object({
    log_group_key   = string               # Key from log_groups map
    filter_pattern  = optional(string, "") # Empty = all logs
    destination_arn = string               # Lambda, Kinesis, or Firehose ARN
    role_arn        = optional(string)     # Required for Kinesis
    distribution    = optional(string, "ByLogStream")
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
