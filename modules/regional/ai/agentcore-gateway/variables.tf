# =============================================================================
# AgentCore Gateway Module - Variables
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
# Gateway Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the AgentCore gateway"
  type        = string
  default     = null
}

variable "authorizer_type" {
  description = "Authorizer type: AWS_IAM, CUSTOM_JWT, or NONE (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.authorizer_type == null || contains(["AWS_IAM", "CUSTOM_JWT", "NONE"], var.authorizer_type)
    error_message = "authorizer_type must be one of: AWS_IAM, CUSTOM_JWT, NONE"
  }
}

variable "jwt_discovery_url" {
  description = "OIDC discovery URL (required when authorizer_type = CUSTOM_JWT)"
  type        = string
  default     = null
}

variable "jwt_allowed_audience" {
  description = "List of allowed JWT audiences"
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption at rest"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Interceptors
# -----------------------------------------------------------------------------

variable "enable_interceptors" {
  description = "Enable Lambda interceptors (overrides tier default)"
  type        = bool
  default     = null
}

variable "interceptors" {
  description = "List of Lambda interceptor configurations (max 2)"
  type = list(object({
    lambda_arn          = string
    interception_points = list(string)
  }))
  default = []

  validation {
    condition     = length(var.interceptors) <= 2
    error_message = "Maximum 2 interceptors allowed"
  }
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
# Targets
# -----------------------------------------------------------------------------

variable "targets" {
  description = "Map of gateway targets"
  type = map(object({
    description           = optional(string)
    target_type           = string # "lambda" or "mcp_server"
    lambda_arn            = optional(string)
    tool_schema           = optional(string) # JSON string for inline_payload
    mcp_server_url        = optional(string)
    mcp_server_secret_arn = optional(string) # API key secret for MCP server auth
    credential_provider = optional(object({
      type                    = string # "oauth2" or "api_key"
      credential_provider_arn = string
      scopes                  = optional(list(string), [])
      api_key_header_name     = optional(string)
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
