# =============================================================================
# AgentCore Memory Module - Variables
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
  description = "Preset tier (basic/starter/standard/enterprise) or null for custom"
  type        = string
  default     = null

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Memory Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the AgentCore memory"
  type        = string
  default     = null
}

variable "event_expiry_duration" {
  description = "Days to expire events, 3-365 (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.event_expiry_duration == null || (var.event_expiry_duration >= 3 && var.event_expiry_duration <= 365)
    error_message = "event_expiry_duration must be between 3 and 365 days"
  }
}

variable "encryption_key_arn" {
  description = "KMS key ARN for encryption (ForceNew - cannot be changed after creation)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# IAM Configuration
# -----------------------------------------------------------------------------

variable "execution_role_arn" {
  description = "ARN of an existing IAM execution role (creates one if null)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Strategies
# -----------------------------------------------------------------------------

variable "strategies" {
  description = "Map of memory strategies. When empty, tier defaults are used. Max 6 strategies per memory."
  type = map(object({
    type                  = string # SEMANTIC, SUMMARIZATION, USER_PREFERENCE, EPISODIC, CUSTOM
    description           = optional(string)
    namespaces            = list(string)           # exactly one, such as "/facts/{actorId}"
    reflection_namespaces = optional(list(string)) # only for EPISODIC
    configuration = optional(object({
      type = string # SEMANTIC_OVERRIDE, SUMMARY_OVERRIDE, USER_PREFERENCE_OVERRIDE, EPISODIC_OVERRIDE
      extraction = optional(object({
        model_id         = string
        append_to_prompt = string
      }))
      consolidation = optional(object({
        model_id         = string
        append_to_prompt = string
      }))
      reflection = optional(object({
        model_id         = string
        append_to_prompt = string
        namespaces       = list(string)
      }))
    }))
  }))
  default = {}

  validation {
    condition     = length(var.strategies) <= 6
    error_message = "Maximum 6 strategies per memory"
  }

  validation {
    condition     = alltrue([for strategy in values(var.strategies) : length(strategy.namespaces) == 1])
    error_message = "Each strategy takes exactly one namespace"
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
