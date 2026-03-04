# =============================================================================
# Cognito Module - Variables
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
# MFA Configuration
# -----------------------------------------------------------------------------

variable "mfa_configuration" {
  description = "MFA configuration: OFF, OPTIONAL, or ON (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.mfa_configuration == null || contains(["OFF", "OPTIONAL", "ON"], var.mfa_configuration)
    error_message = "mfa_configuration must be one of: OFF, OPTIONAL, ON"
  }
}

# -----------------------------------------------------------------------------
# Password Policy
# -----------------------------------------------------------------------------

variable "password_min_length" {
  description = "Minimum password length (overrides tier default)"
  type        = number
  default     = null

  validation {
    condition     = var.password_min_length == null || (var.password_min_length >= 6 && var.password_min_length <= 99)
    error_message = "password_min_length must be between 6 and 99"
  }
}

variable "password_require_uppercase" {
  description = "Require at least one uppercase letter (overrides tier default)"
  type        = bool
  default     = null
}

variable "password_require_lowercase" {
  description = "Require at least one lowercase letter (overrides tier default)"
  type        = bool
  default     = null
}

variable "password_require_numbers" {
  description = "Require at least one number (overrides tier default)"
  type        = bool
  default     = null
}

variable "password_require_symbols" {
  description = "Require at least one symbol (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# User Pool Settings
# -----------------------------------------------------------------------------

variable "auto_verified_attributes" {
  description = "Attributes to auto-verify (email, phone_number)"
  type        = list(string)
  default     = ["email"]
}

variable "schema_attributes" {
  description = "Custom schema attributes for the user pool"
  type = list(object({
    name     = string
    type     = string
    required = bool
    mutable  = bool
  }))
  default = []
}

variable "lambda_config" {
  description = "Map of Lambda trigger name to Lambda function ARN (e.g., { pre_sign_up = \"arn:...\" })"
  type        = map(string)
  default     = {}
}

variable "advanced_security_mode" {
  description = "Advanced security mode: OFF, AUDIT, or ENFORCED (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.advanced_security_mode == null || contains(["OFF", "AUDIT", "ENFORCED"], var.advanced_security_mode)
    error_message = "advanced_security_mode must be one of: OFF, AUDIT, ENFORCED"
  }
}

# -----------------------------------------------------------------------------
# User Pool Client
# -----------------------------------------------------------------------------

variable "callback_urls" {
  description = "List of allowed callback URLs for the user pool client"
  type        = list(string)
  default     = []
}

variable "logout_urls" {
  description = "List of allowed logout URLs for the user pool client"
  type        = list(string)
  default     = []
}

variable "allowed_oauth_flows" {
  description = "List of allowed OAuth flows (code, implicit, client_credentials)"
  type        = list(string)
  default     = ["code"]
}

variable "allowed_oauth_scopes" {
  description = "List of allowed OAuth scopes"
  type        = list(string)
  default     = ["openid", "email", "profile"]
}

variable "allowed_oauth_flows_user_pool_client" {
  description = "Whether the client is allowed to use OAuth flows"
  type        = bool
  default     = true
}

variable "generate_secret" {
  description = "Whether to generate a client secret"
  type        = bool
  default     = false
}

variable "explicit_auth_flows" {
  description = "List of explicit authentication flows"
  type        = list(string)
  default     = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
}

variable "access_token_validity" {
  description = "Access token validity in hours"
  type        = number
  default     = 1

  validation {
    condition     = var.access_token_validity >= 1 && var.access_token_validity <= 24
    error_message = "access_token_validity must be between 1 and 24 hours"
  }
}

variable "id_token_validity" {
  description = "ID token validity in hours"
  type        = number
  default     = 1

  validation {
    condition     = var.id_token_validity >= 1 && var.id_token_validity <= 24
    error_message = "id_token_validity must be between 1 and 24 hours"
  }
}

variable "refresh_token_validity" {
  description = "Refresh token validity in days"
  type        = number
  default     = 30

  validation {
    condition     = var.refresh_token_validity >= 1 && var.refresh_token_validity <= 3650
    error_message = "refresh_token_validity must be between 1 and 3650 days"
  }
}

# -----------------------------------------------------------------------------
# User Pool Domain
# -----------------------------------------------------------------------------

variable "domain_prefix" {
  description = "Domain prefix for the Cognito hosted UI (creates user pool domain if provided)"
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
