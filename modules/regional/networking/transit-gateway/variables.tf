# =============================================================================
# Transit Gateway Module - Variables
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
# Transit Gateway Configuration
# -----------------------------------------------------------------------------

variable "amazon_side_asn" {
  description = "Private ASN for the Amazon side of a BGP session (64512-65534 for 16-bit, or 4200000000-4294967294 for 32-bit)"
  type        = number
  default     = 64512

  validation {
    condition     = (var.amazon_side_asn >= 64512 && var.amazon_side_asn <= 65534) || (var.amazon_side_asn >= 4200000000 && var.amazon_side_asn <= 4294967294)
    error_message = "amazon_side_asn must be 64512-65534 (16-bit) or 4200000000-4294967294 (32-bit)"
  }
}

variable "auto_accept_shared_attachments" {
  description = "Auto accept shared attachments (overrides tier default)"
  type        = bool
  default     = null
}

variable "dns_support" {
  description = "Enable DNS support on the Transit Gateway (overrides tier default)"
  type        = bool
  default     = null
}

variable "vpn_ecmp_support" {
  description = "Enable VPN ECMP (Equal Cost Multi-Path) support"
  type        = bool
  default     = true
}

variable "default_route_table_association" {
  description = "Whether resource attachments are automatically associated with the default route table"
  type        = string
  default     = "enable"

  validation {
    condition     = contains(["enable", "disable"], var.default_route_table_association)
    error_message = "default_route_table_association must be enable or disable"
  }
}

variable "default_route_table_propagation" {
  description = "Whether resource attachments automatically propagate routes to the default route table"
  type        = string
  default     = "enable"

  validation {
    condition     = contains(["enable", "disable"], var.default_route_table_propagation)
    error_message = "default_route_table_propagation must be enable or disable"
  }
}

# -----------------------------------------------------------------------------
# VPC Attachments
# -----------------------------------------------------------------------------

variable "vpc_attachments" {
  description = "Map of VPC attachments to create"
  type = map(object({
    vpc_id                                          = string
    subnet_ids                                      = list(string)
    appliance_mode_support                          = optional(bool, false)
    dns_support                                     = optional(bool, true)
    transit_gateway_default_route_table_association = optional(bool, true)
    transit_gateway_default_route_table_propagation = optional(bool, true)
    tags                                            = optional(map(string), {})
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# RAM Sharing (Cross-Account)
# -----------------------------------------------------------------------------

variable "enable_ram_sharing" {
  description = "Enable RAM resource share for cross-account Transit Gateway sharing (overrides tier default)"
  type        = bool
  default     = null
}

variable "ram_principals" {
  description = "List of principals (account IDs or organization ARN) to share the Transit Gateway with"
  type        = list(string)
  default     = []
}

variable "ram_allow_external_principals" {
  description = "Allow external principals (accounts outside the organization) in the RAM share"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
