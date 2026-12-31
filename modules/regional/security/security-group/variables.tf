# =============================================================================
# Security Group Module - Variables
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
  description = "VPC ID where security group will be created"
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
# Security Group Type
# -----------------------------------------------------------------------------

variable "type" {
  description = "Security group type preset: alb, web, app, database, cache, bastion, or custom"
  type        = string
  default     = "custom"

  validation {
    condition     = contains(["alb", "web", "app", "database", "cache", "bastion", "custom"], var.type)
    error_message = "type must be one of: alb, web, app, database, cache, bastion, custom"
  }
}

variable "description" {
  description = "Security group description"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Preset Configuration
# -----------------------------------------------------------------------------

variable "app_port" {
  description = "Application port (used by web and app presets)"
  type        = number
  default     = 8080
}

variable "database_engine" {
  description = "Database engine for database preset: postgresql, mysql, or redis"
  type        = string
  default     = "postgresql"

  validation {
    condition     = contains(["postgresql", "mysql", "redis"], var.database_engine)
    error_message = "database_engine must be one of: postgresql, mysql, redis"
  }
}

variable "source_security_group_ids" {
  description = "List of source security group IDs for ingress rules (used by presets)"
  type        = list(string)
  default     = []
}

variable "allowed_cidr_blocks" {
  description = "List of CIDR blocks for ingress rules (used by alb and bastion presets). When null, alb is open to the internet and bastion accepts no SSH"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# Custom Rules
# -----------------------------------------------------------------------------

variable "ingress_rules" {
  description = "List of custom ingress rules"
  type = list(object({
    description              = optional(string, "")
    from_port                = number
    to_port                  = number
    protocol                 = string
    cidr_blocks              = optional(list(string), [])
    ipv6_cidr_blocks         = optional(list(string), [])
    source_security_group_id = optional(string, null)
    self                     = optional(bool, false)
  }))
  default = []

  validation {
    condition = alltrue([for r in var.ingress_rules :
      (length(r.cidr_blocks) + length(r.ipv6_cidr_blocks) > 0 ? 1 : 0) + (r.source_security_group_id != null ? 1 : 0) + (r.self ? 1 : 0) == 1
    ])
    error_message = "Each ingress rule needs one kind of source: CIDR blocks, source_security_group_id or self. Use one rule for each kind."
  }
}

variable "egress_rules" {
  description = "List of custom egress rules (overrides default egress)"
  type = list(object({
    description                   = optional(string, "")
    from_port                     = number
    to_port                       = number
    protocol                      = string
    cidr_blocks                   = optional(list(string), [])
    ipv6_cidr_blocks              = optional(list(string), [])
    destination_security_group_id = optional(string, null)
  }))
  default = null
}

# -----------------------------------------------------------------------------
# Egress Configuration
# -----------------------------------------------------------------------------

variable "allow_all_egress" {
  description = "Allow all outbound traffic (overrides tier default if provided)"
  type        = bool
  default     = null
}

variable "egress_cidr_blocks" {
  description = "CIDR blocks for default egress rule (when allow_all_egress is true)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# -----------------------------------------------------------------------------
# Tags
# -----------------------------------------------------------------------------

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
