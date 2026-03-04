# =============================================================================
# OpenSearch Serverless Module - Variables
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
# Collection Configuration
# -----------------------------------------------------------------------------

variable "collection_type" {
  description = "Type of OpenSearch Serverless collection (VECTORSEARCH, SEARCH, TIMESERIES)"
  type        = string
  default     = "VECTORSEARCH"

  validation {
    condition     = contains(["VECTORSEARCH", "SEARCH", "TIMESERIES"], var.collection_type)
    error_message = "collection_type must be one of: VECTORSEARCH, SEARCH, TIMESERIES"
  }
}

variable "description" {
  description = "Description of the OpenSearch Serverless collection"
  type        = string
  default     = null
}

variable "standby_replicas" {
  description = "Standby replicas configuration: ENABLED or DISABLED (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.standby_replicas == null || contains(["ENABLED", "DISABLED"], var.standby_replicas)
    error_message = "standby_replicas must be one of: ENABLED, DISABLED"
  }
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "network_policy_type" {
  description = "Network policy type: public or vpc (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.network_policy_type == null || contains(["public", "vpc"], var.network_policy_type)
    error_message = "network_policy_type must be one of: public, vpc"
  }
}

variable "vpc_endpoint_id" {
  description = "VPC endpoint ID for OpenSearch Serverless (required when network_policy_type = vpc)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Encryption Configuration
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "KMS key ARN for customer-managed encryption (overrides tier default)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Access Configuration
# -----------------------------------------------------------------------------

variable "access_policy_principals" {
  description = "List of IAM principal ARNs for data access to the collection"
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
