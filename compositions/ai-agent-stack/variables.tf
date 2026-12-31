# =============================================================================
# AI Agent Stack Composition - Variables
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Variables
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
# Cognito Configuration
# -----------------------------------------------------------------------------

variable "cognito_callback_urls" {
  description = "List of allowed callback URLs for the Cognito client"
  type        = list(string)
  default     = ["http://localhost:3000/callback"]
}

variable "cognito_logout_urls" {
  description = "List of allowed logout URLs for the Cognito client"
  type        = list(string)
  default     = ["http://localhost:3000/logout"]
}

variable "cognito_domain_prefix" {
  description = "Cognito hosted UI domain prefix (optional)"
  type        = string
  default     = null
}

variable "cognito_allowed_oauth_flows" {
  description = "Allowed OAuth flows"
  type        = list(string)
  default     = ["code"]
}

variable "cognito_allowed_oauth_scopes" {
  description = "Allowed OAuth scopes"
  type        = list(string)
  default     = ["openid", "email", "profile"]
}

# -----------------------------------------------------------------------------
# Lambda Configuration
# -----------------------------------------------------------------------------

variable "runtime" {
  description = "Lambda runtime (e.g., python3.13, nodejs24.x)"
  type        = string
  default     = null
}

variable "handler" {
  description = "Function entrypoint (e.g., index.handler)"
  type        = string
  default     = null
}

variable "filename" {
  description = "Path to the function deployment package (local .zip file)"
  type        = string
  default     = null
}

variable "s3_bucket" {
  description = "S3 bucket containing the function deployment package"
  type        = string
  default     = null
}

variable "s3_key" {
  description = "S3 key of the function deployment package"
  type        = string
  default     = null
}

variable "image_uri" {
  description = "ECR image URI for container-based Lambda"
  type        = string
  default     = null
}

variable "package_type" {
  description = "Lambda deployment package type: Zip or Image"
  type        = string
  default     = "Zip"

  validation {
    condition     = contains(["Zip", "Image"], var.package_type)
    error_message = "package_type must be one of: Zip, Image"
  }
}

variable "lambda_environment_variables" {
  description = "Additional environment variables for the Lambda function"
  type        = map(string)
  default     = {}
}

variable "lambda_policy_statements" {
  description = "Extra permissions for the function. Access to the resources created by this composition is already included"
  type = list(object({
    actions   = list(string)
    resources = list(string)
  }))
  default = []
}

variable "vpc_subnet_ids" {
  description = "List of subnet IDs for VPC-attached Lambda"
  type        = list(string)
  default     = []
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs for VPC-attached Lambda"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# API Gateway Configuration
# -----------------------------------------------------------------------------

variable "api_routes" {
  description = "Map of API routes with method and path. Callers need a token from the Cognito user pool, unless the route is public"
  type = map(object({
    method = string
    path   = string
    public = optional(bool, false)
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Optional Components
# -----------------------------------------------------------------------------

variable "create_dynamodb" {
  description = "Create a DynamoDB table for agent state/sessions"
  type        = bool
  default     = true
}

variable "dynamodb_hash_key" {
  description = "DynamoDB partition key attribute name"
  type        = string
  default     = "id"
}

variable "dynamodb_hash_key_type" {
  description = "DynamoDB partition key type: S, N, or B"
  type        = string
  default     = "S"

  validation {
    condition     = contains(["S", "N", "B"], var.dynamodb_hash_key_type)
    error_message = "dynamodb_hash_key_type must be one of: S, N, B"
  }
}

variable "dynamodb_range_key" {
  description = "DynamoDB sort key attribute name (optional)"
  type        = string
  default     = null
}

variable "create_s3" {
  description = "Create an S3 bucket for agent artifacts/documents"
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
