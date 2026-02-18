# =============================================================================
# ACM Certificate Module - Variables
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

variable "domain_name" {
  description = "Primary domain name for the certificate"
  type        = string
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
# Certificate Configuration
# -----------------------------------------------------------------------------

variable "subject_alternative_names" {
  description = "List of additional domain names (SANs) for the certificate"
  type        = list(string)
  default     = []
}

variable "wildcard" {
  description = "Include wildcard subdomain (*.domain.com)"
  type        = bool
  default     = true
}

variable "validation_method" {
  description = "Validation method: DNS or EMAIL"
  type        = string
  default     = "DNS"

  validation {
    condition     = contains(["DNS", "EMAIL"], var.validation_method)
    error_message = "Validation method must be DNS or EMAIL"
  }
}

# -----------------------------------------------------------------------------
# DNS Validation
# -----------------------------------------------------------------------------

variable "zone_id" {
  description = "Route 53 hosted zone ID for DNS validation (required for DNS validation)"
  type        = string
  default     = null
}

variable "create_validation_records" {
  description = "Create Route 53 validation records automatically"
  type        = bool
  default     = true
}

variable "wait_for_validation" {
  description = "Wait for certificate validation to complete"
  type        = bool
  default     = true
}

variable "validation_timeout" {
  description = "Timeout for certificate validation (e.g., 45m)"
  type        = string
  default     = "45m"
}

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

variable "transparency_logging_enabled" {
  description = "Enable Certificate Transparency logging"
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
