# =============================================================================
# AgentCore Stack Example - Variables
# =============================================================================

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "my-agent"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "container_uri" {
  description = "ECR image URI for the agent container"
  type        = string
}
