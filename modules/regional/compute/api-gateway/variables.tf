# =============================================================================
# API Gateway Module - Variables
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
# API Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the API Gateway"
  type        = string
  default     = null
}

variable "protocol_type" {
  description = "API protocol type: HTTP or WEBSOCKET"
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "WEBSOCKET"], var.protocol_type)
    error_message = "protocol_type must be one of: HTTP, WEBSOCKET"
  }
}

variable "cors_configuration" {
  description = "CORS configuration for the API"
  type = object({
    allow_origins     = optional(list(string), ["*"])
    allow_methods     = optional(list(string), ["*"])
    allow_headers     = optional(list(string), ["*"])
    expose_headers    = optional(list(string), [])
    max_age           = optional(number, 0)
    allow_credentials = optional(bool, false)
  })
  default = null
}

# -----------------------------------------------------------------------------
# Stage Configuration
# -----------------------------------------------------------------------------

variable "stage_name" {
  description = "Name of the default stage"
  type        = string
  default     = "$default"
}

variable "auto_deploy" {
  description = "Whether updates are automatically deployed (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "enable_access_logs" {
  description = "Enable access logging to CloudWatch (overrides tier default)"
  type        = bool
  default     = null
}

variable "log_retention_days" {
  description = "CloudWatch log group retention in days"
  type        = number
  default     = 14

  validation {
    condition     = contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.log_retention_days)
    error_message = "log_retention_days must be a valid CloudWatch log retention value"
  }
}

# -----------------------------------------------------------------------------
# Throttling
# -----------------------------------------------------------------------------

variable "throttling_burst_limit" {
  description = "Throttling burst limit (overrides tier default)"
  type        = number
  default     = null
}

variable "throttling_rate_limit" {
  description = "Throttling rate limit in requests per second (overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Routes
# -----------------------------------------------------------------------------

variable "routes" {
  description = "Map of API routes with their integrations"
  type = map(object({
    method             = string
    path               = string
    integration_type   = optional(string, "AWS_PROXY")
    integration_uri    = string
    authorization_type = optional(string, "NONE")
    authorizer_id      = optional(string)
    jwt_authorizer     = optional(string) # key of jwt_authorizers
  }))
  default = {}

  validation {
    condition     = alltrue([for r in var.routes : r.jwt_authorizer == null || contains(keys(var.jwt_authorizers), coalesce(r.jwt_authorizer, "-"))])
    error_message = "jwt_authorizer must be a key of jwt_authorizers"
  }
}

variable "jwt_authorizers" {
  description = "Map of JWT authorizers, such as a Cognito user pool. Routes refer to them by key"
  type = map(object({
    issuer           = string
    audience         = list(string)
    identity_sources = optional(list(string), ["$request.header.Authorization"])
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Custom Domain
# -----------------------------------------------------------------------------

variable "domain_name" {
  description = "Custom domain name for the API"
  type        = string
  default     = null
}

variable "certificate_arn" {
  description = "ACM certificate ARN for custom domain"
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
