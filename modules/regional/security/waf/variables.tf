# =============================================================================
# WAF Module - Variables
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
# WAF Configuration
# -----------------------------------------------------------------------------

variable "scope" {
  description = "WAF scope: REGIONAL (ALB, API Gateway) or CLOUDFRONT"
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["REGIONAL", "CLOUDFRONT"], var.scope)
    error_message = "Scope must be REGIONAL or CLOUDFRONT"
  }
}

variable "description" {
  description = "Description for the Web ACL"
  type        = string
  default     = null
}

variable "default_action" {
  description = "Default action for requests not matching any rule (allow or block)"
  type        = string
  default     = "allow"

  validation {
    condition     = contains(["allow", "block"], var.default_action)
    error_message = "Default action must be allow or block"
  }
}

# -----------------------------------------------------------------------------
# AWS Managed Rules
# -----------------------------------------------------------------------------

variable "enable_common_rules" {
  description = "Enable AWS Common Rule Set (overrides tier default)"
  type        = bool
  default     = null
}

variable "common_rules_to_count" {
  description = "Rules of the AWS Common Rule Set that only count requests instead of blocking them. SizeRestrictions_BODY blocks every body over 8 KB, which includes most file uploads"
  type        = set(string)
  default     = []
}

variable "enable_known_bad_inputs" {
  description = "Enable AWS Known Bad Inputs Rule Set (overrides tier default)"
  type        = bool
  default     = null
}

variable "enable_sql_injection" {
  description = "Enable AWS SQL Injection Rule Set (overrides tier default)"
  type        = bool
  default     = null
}

variable "enable_linux_rules" {
  description = "Enable AWS Linux Operating System Rule Set"
  type        = bool
  default     = false
}

variable "enable_php_rules" {
  description = "Enable AWS PHP Application Rule Set"
  type        = bool
  default     = false
}

variable "enable_wordpress_rules" {
  description = "Enable AWS WordPress Application Rule Set"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Bot Control (Enterprise)
# -----------------------------------------------------------------------------

variable "enable_bot_control" {
  description = "Enable AWS Bot Control (overrides tier default)"
  type        = bool
  default     = null
}

variable "bot_control_inspection_level" {
  description = "Bot Control inspection level: COMMON or TARGETED"
  type        = string
  default     = "COMMON"

  validation {
    condition     = contains(["COMMON", "TARGETED"], var.bot_control_inspection_level)
    error_message = "Bot Control inspection level must be COMMON or TARGETED"
  }
}

# -----------------------------------------------------------------------------
# Rate Limiting
# -----------------------------------------------------------------------------

variable "enable_rate_limiting" {
  description = "Enable rate limiting rule (overrides tier default)"
  type        = bool
  default     = null
}

variable "rate_limit" {
  description = "Maximum requests per 5 minutes from a single IP (overrides tier default)"
  type        = number
  default     = null
}

variable "rate_limit_action" {
  description = "Action when rate limit is exceeded (block or count)"
  type        = string
  default     = "block"

  validation {
    condition     = contains(["block", "count"], var.rate_limit_action)
    error_message = "Rate limit action must be block or count"
  }
}

# -----------------------------------------------------------------------------
# IP Sets
# -----------------------------------------------------------------------------

variable "ip_allowlist" {
  description = "List of IP addresses/CIDRs to always allow"
  type        = list(string)
  default     = []
}

variable "ip_blocklist" {
  description = "List of IP addresses/CIDRs to always block"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Geo Restrictions
# -----------------------------------------------------------------------------

variable "geo_blocklist" {
  description = "List of country codes to block (ISO 3166-1 alpha-2)"
  type        = list(string)
  default     = []
}

variable "geo_allowlist" {
  description = "List of country codes to allow (blocks all others if set)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Custom Rules
# -----------------------------------------------------------------------------

variable "custom_rules" {
  description = "List of custom WAF rules"
  type = list(object({
    name     = string
    priority = number
    action   = string # allow, block, count

    # Statement type (only one should be set)
    byte_match_statement = optional(object({
      field_to_match = object({
        type = string # body, headers, method, query_string, single_header, single_query_argument, uri_path
        name = optional(string)
      })
      positional_constraint = string # EXACTLY, STARTS_WITH, ENDS_WITH, CONTAINS, CONTAINS_WORD
      search_string         = string
      text_transformations = list(object({
        priority = number
        type     = string # NONE, COMPRESS_WHITE_SPACE, HTML_ENTITY_DECODE, LOWERCASE, CMD_LINE, URL_DECODE
      }))
    }))

    regex_match_statement = optional(object({
      field_to_match = object({
        type = string
        name = optional(string)
      })
      regex_string = string
      text_transformations = list(object({
        priority = number
        type     = string
      }))
    }))
  }))
  default = []
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "logging_enabled" {
  description = "Enable WAF logging (overrides tier default)"
  type        = bool
  default     = null
}

variable "log_destination_arns" {
  description = "List of log destination ARNs (CloudWatch Log Group, S3 bucket, or Kinesis Firehose)"
  type        = list(string)
  default     = []
}

variable "logging_filter" {
  description = "Filter for logging (default logs all)"
  type = object({
    default_behavior = string # KEEP or DROP
    filters = optional(list(object({
      behavior    = string # KEEP or DROP
      requirement = string # MEETS_ALL or MEETS_ANY
      conditions = list(object({
        action_condition = optional(object({
          action = string # ALLOW, BLOCK, COUNT
        }))
        label_name_condition = optional(object({
          label_name = string
        }))
      }))
    })), [])
  })
  default = {
    default_behavior = "KEEP"
    filters          = []
  }
}

# -----------------------------------------------------------------------------
# Association
# -----------------------------------------------------------------------------

variable "resource_arns" {
  description = "List of resource ARNs to associate with the Web ACL (ALB, API Gateway, AppSync)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
