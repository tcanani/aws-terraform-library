# =============================================================================
# Network Stack Composition - Variables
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
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# VPC Configuration
# -----------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones (if null, uses tier default count)"
  type        = list(string)
  default     = null
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in VPC"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in VPC"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# NAT Configuration
# -----------------------------------------------------------------------------

variable "nat_strategy" {
  description = "NAT strategy (overrides tier default): single, ha, per_az"
  type        = string
  default     = null

  validation {
    condition     = var.nat_strategy == null || contains(["single", "ha", "per_az"], var.nat_strategy)
    error_message = "NAT strategy must be single, ha, or per_az"
  }
}

# -----------------------------------------------------------------------------
# Flow Logs
# -----------------------------------------------------------------------------

variable "enable_flow_logs" {
  description = "Enable VPC flow logs"
  type        = bool
  default     = true
}

variable "flow_logs_retention_days" {
  description = "Flow logs retention in days"
  type        = number
  default     = 14
}

# -----------------------------------------------------------------------------
# Security Groups
# -----------------------------------------------------------------------------

variable "app_port" {
  description = "Application port for the app security group ingress rule"
  type        = number
  default     = 80
}

variable "create_alb_security_group" {
  description = "Create ALB security group"
  type        = bool
  default     = true
}

variable "create_app_security_group" {
  description = "Create application security group"
  type        = bool
  default     = true
}

variable "create_database_security_group" {
  description = "Create database security group"
  type        = bool
  default     = true
}

variable "create_cache_security_group" {
  description = "Create cache security group"
  type        = bool
  default     = true
}

variable "create_bastion_security_group" {
  description = "Create bastion security group"
  type        = bool
  default     = false
}

variable "bastion_allowed_cidrs" {
  description = "CIDRs allowed to access bastion"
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
