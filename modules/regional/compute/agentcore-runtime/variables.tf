# =============================================================================
# AgentCore Runtime Module - Variables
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
# Artifact Configuration
# -----------------------------------------------------------------------------

variable "description" {
  description = "Description of the AgentCore runtime"
  type        = string
  default     = null
}

variable "artifact_type" {
  description = "Artifact type: container (ECR image) or code (S3 Python package)"
  type        = string
  default     = "container"

  validation {
    condition     = contains(["container", "code"], var.artifact_type)
    error_message = "artifact_type must be one of: container, code"
  }
}

variable "container_uri" {
  description = "ECR image URI (required when artifact_type = container)"
  type        = string
  default     = null
}

variable "code_s3_bucket" {
  description = "S3 bucket containing agent code (required when artifact_type = code)"
  type        = string
  default     = null
}

variable "code_s3_prefix" {
  description = "S3 prefix for agent code"
  type        = string
  default     = null
}

variable "code_s3_version_id" {
  description = "S3 object version ID for agent code"
  type        = string
  default     = null
}

variable "code_runtime" {
  description = "Python runtime version for code artifact"
  type        = string
  default     = "PYTHON_3_12"

  validation {
    condition     = contains(["PYTHON_3_10", "PYTHON_3_11", "PYTHON_3_12", "PYTHON_3_13", "PYTHON_3_14"], var.code_runtime)
    error_message = "code_runtime must be one of: PYTHON_3_10, PYTHON_3_11, PYTHON_3_12, PYTHON_3_13, PYTHON_3_14"
  }
}

variable "code_entry_point" {
  description = "Entry point files for code artifact"
  type        = list(string)
  default     = ["main.py"]
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "network_mode" {
  description = "Network mode: PUBLIC or VPC (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.network_mode == null || contains(["PUBLIC", "VPC"], var.network_mode)
    error_message = "network_mode must be one of: PUBLIC, VPC"
  }
}

variable "vpc_subnet_ids" {
  description = "List of subnet IDs for VPC mode"
  type        = list(string)
  default     = []
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs for VPC mode"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Protocol Configuration
# -----------------------------------------------------------------------------

variable "server_protocol" {
  description = "Server protocol: HTTP, MCP, or A2A (overrides tier default)"
  type        = string
  default     = null

  validation {
    condition     = var.server_protocol == null || contains(["HTTP", "MCP", "A2A"], var.server_protocol)
    error_message = "server_protocol must be one of: HTTP, MCP, A2A"
  }
}

# -----------------------------------------------------------------------------
# Auth Configuration
# -----------------------------------------------------------------------------

variable "model_arns" {
  description = "ARNs of the Bedrock models and inference profiles that the agent may call. An inference profile also needs the model ARN of each region it uses. When null, every model"
  type        = list(string)
  default     = null
}

variable "enable_jwt_auth" {
  description = "Enable JWT authorizer for inbound requests (overrides tier default)"
  type        = bool
  default     = null
}

variable "jwt_discovery_url" {
  description = "OIDC discovery URL for JWT auth (required when enable_jwt_auth = true)"
  type        = string
  default     = null
}

variable "jwt_allowed_audience" {
  description = "List of allowed JWT audiences"
  type        = list(string)
  default     = []
}

variable "jwt_allowed_clients" {
  description = "List of allowed JWT client IDs"
  type        = list(string)
  default     = []
}

variable "jwt_allowed_scopes" {
  description = "List of allowed JWT scopes"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Lifecycle Configuration
# -----------------------------------------------------------------------------

variable "idle_session_timeout" {
  description = "Idle session timeout in seconds (overrides tier default)"
  type        = number
  default     = null
}

variable "max_lifetime" {
  description = "Maximum session lifetime in seconds (overrides tier default)"
  type        = number
  default     = null
}

# -----------------------------------------------------------------------------
# Runtime Configuration
# -----------------------------------------------------------------------------

variable "environment_variables" {
  description = "Environment variables for the runtime (max 50)"
  type        = map(string)
  default     = {}

  validation {
    condition     = length(var.environment_variables) <= 50
    error_message = "Maximum 50 environment variables allowed"
  }
}

# -----------------------------------------------------------------------------
# IAM Configuration
# -----------------------------------------------------------------------------

variable "execution_role_arn" {
  description = "ARN of an existing IAM execution role (creates one if null)"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Endpoint Configuration
# -----------------------------------------------------------------------------

variable "create_endpoint" {
  description = "Create an additional named runtime endpoint"
  type        = bool
  default     = false
}

variable "endpoint_name" {
  description = "Name for the additional runtime endpoint"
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
