# =============================================================================
# VPC Endpoints Module - Variables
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

variable "vpc_id" {
  description = "VPC ID to create endpoints in"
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
# Endpoint Configuration
# -----------------------------------------------------------------------------

variable "subnet_ids" {
  description = "List of subnet IDs for interface endpoints (typically private subnets)"
  type        = list(string)
  default     = []
}

variable "gateway_endpoints" {
  description = "List of gateway endpoint service names to create (overrides tier default)"
  type        = list(string)
  default     = null

  validation {
    condition = var.gateway_endpoints == null || alltrue([
      for ep in coalesce(var.gateway_endpoints, []) : contains(["s3", "dynamodb"], ep)
    ])
    error_message = "gateway_endpoints must contain only s3 and/or dynamodb"
  }
}

variable "interface_endpoints" {
  description = "List of interface endpoint service names to create (overrides tier default)"
  type        = list(string)
  default     = null
}

variable "private_dns_enabled" {
  description = "Enable private DNS for interface endpoints"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Route Tables (for Gateway Endpoints)
# -----------------------------------------------------------------------------

variable "route_table_ids" {
  description = "List of route table IDs to associate with gateway endpoints"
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
