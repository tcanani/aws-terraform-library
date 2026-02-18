# =============================================================================
# VPC Module - Variables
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
# VPC Configuration
# -----------------------------------------------------------------------------

variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid CIDR notation"
  }
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
  default     = true
}

variable "instance_tenancy" {
  description = "Instance tenancy option (default/dedicated)"
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "dedicated"], var.instance_tenancy)
    error_message = "instance_tenancy must be one of: default, dedicated"
  }
}

# -----------------------------------------------------------------------------
# Availability Zones
# -----------------------------------------------------------------------------

variable "azs" {
  description = "List of availability zones (overrides tier default if provided)"
  type        = list(string)
  default     = null
}

variable "az_count" {
  description = "Number of AZs to use (ignored if azs is provided)"
  type        = number
  default     = null

  validation {
    condition     = var.az_count == null || (var.az_count >= 1 && var.az_count <= 6)
    error_message = "az_count must be between 1 and 6"
  }
}

# -----------------------------------------------------------------------------
# Subnet Configuration
# -----------------------------------------------------------------------------

variable "public_subnet_suffix" {
  description = "Suffix to append to public subnet names"
  type        = string
  default     = "public"
}

variable "private_subnet_suffix" {
  description = "Suffix to append to private subnet names"
  type        = string
  default     = "private"
}

variable "data_subnet_suffix" {
  description = "Suffix to append to data subnet names"
  type        = string
  default     = "data"
}

variable "create_data_subnets" {
  description = "Whether to create data subnets (for RDS, ElastiCache)"
  type        = bool
  default     = true
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets (auto-calculated if null)"
  type        = list(string)
  default     = null
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets (auto-calculated if null)"
  type        = list(string)
  default     = null
}

variable "data_subnet_cidrs" {
  description = "List of CIDR blocks for data subnets (auto-calculated if null)"
  type        = list(string)
  default     = null
}

# -----------------------------------------------------------------------------
# Flow Logs Configuration
# -----------------------------------------------------------------------------

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs (overrides tier default if provided)"
  type        = bool
  default     = null
}

variable "flow_logs_destination" {
  description = "Flow logs destination: s3, cloudwatch, or both"
  type        = string
  default     = null

  validation {
    condition     = var.flow_logs_destination == null || contains(["s3", "cloudwatch", "both"], var.flow_logs_destination)
    error_message = "flow_logs_destination must be one of: s3, cloudwatch, both"
  }
}

variable "flow_logs_retention_days" {
  description = "Flow logs retention in days (for CloudWatch)"
  type        = number
  default     = null

  validation {
    condition     = var.flow_logs_retention_days == null || contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow_logs_retention_days)
    error_message = "flow_logs_retention_days must be a valid CloudWatch Logs retention value"
  }
}

variable "flow_logs_traffic_type" {
  description = "Type of traffic to log: ACCEPT, REJECT, or ALL"
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.flow_logs_traffic_type)
    error_message = "flow_logs_traffic_type must be one of: ACCEPT, REJECT, ALL"
  }
}

variable "flow_logs_s3_bucket_arn" {
  description = "S3 bucket ARN for flow logs (required if destination includes s3)"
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

variable "public_subnet_tags" {
  description = "Additional tags for public subnets"
  type        = map(string)
  default     = {}
}

variable "private_subnet_tags" {
  description = "Additional tags for private subnets"
  type        = map(string)
  default     = {}
}

variable "data_subnet_tags" {
  description = "Additional tags for data subnets"
  type        = map(string)
  default     = {}
}
