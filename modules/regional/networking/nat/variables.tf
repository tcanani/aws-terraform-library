# =============================================================================
# NAT Gateway Module - Variables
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
  description = "VPC ID where NAT Gateway(s) will be created"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for NAT Gateway placement"
  type        = list(string)
}

variable "private_route_table_ids" {
  description = "List of private route table IDs to add NAT routes"
  type        = list(string)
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
# NAT Strategy
# -----------------------------------------------------------------------------

variable "strategy" {
  description = "NAT Gateway strategy: single (1 NAT), ha (2 NATs), per_az (1 per AZ)"
  type        = string
  default     = null

  validation {
    condition     = var.strategy == null || contains(["none", "single", "ha", "per_az"], var.strategy)
    error_message = "strategy must be one of: none, single, ha, per_az"
  }
}

variable "enabled" {
  description = "Whether to create NAT Gateway(s). Set to false for public-only workloads"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Data Subnet Routes (optional)
# -----------------------------------------------------------------------------

variable "data_route_table_ids" {
  description = "List of data route table IDs to add NAT routes (optional)"
  type        = list(string)
  default     = []
}

variable "enable_data_subnet_nat" {
  description = "Whether to add NAT routes to data subnets"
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
