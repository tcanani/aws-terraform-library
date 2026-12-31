# =============================================================================
# CI/CD Stack Composition - Variables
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
  default     = "standard"

  validation {
    condition     = var.tier == null || contains(["basic", "starter", "standard", "enterprise"], var.tier)
    error_message = "Tier must be one of: basic, starter, standard, enterprise, or null for custom"
  }
}

# -----------------------------------------------------------------------------
# Feature Toggles (tier-controlled)
# -----------------------------------------------------------------------------

variable "enabled" {
  description = "Whether to create any resources (overrides tier default)"
  type        = bool
  default     = null
}

variable "create_pipeline" {
  description = "Whether to create a CodePipeline (overrides tier default)"
  type        = bool
  default     = null
}

variable "create_deploy" {
  description = "Whether to create a CodeDeploy application (overrides tier default)"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# CodeBuild Configuration
# -----------------------------------------------------------------------------

variable "source_type" {
  description = "Source type (CODEPIPELINE, CODECOMMIT, GITHUB, S3, etc.)"
  type        = string
  default     = "CODEPIPELINE"
}

variable "source_location" {
  description = "Source repository location/URL"
  type        = string
  default     = null
}

variable "buildspec" {
  description = "Buildspec content or file path"
  type        = string
  default     = null
}

variable "build_image" {
  description = "Docker image for the build environment"
  type        = string
  default     = "aws/codebuild/amazonlinux-x86_64-standard:6.0"
}

variable "build_bucket_arns" {
  description = "ARNs of other S3 buckets that the builds may read and write. The artifact bucket of the pipeline is always included"
  type        = list(string)
  default     = []
}

variable "environment_variables" {
  description = "Build environment variables"
  type = list(object({
    name  = string
    value = string
    type  = string
  }))
  default = []
}

variable "vpc_config" {
  description = "VPC configuration for private builds"
  type = object({
    vpc_id             = string
    subnets            = list(string)
    security_group_ids = list(string)
  })
  default = null
}

# -----------------------------------------------------------------------------
# CodePipeline Configuration
# -----------------------------------------------------------------------------

variable "stages" {
  description = "Pipeline stages configuration"
  type = list(object({
    name = string
    actions = list(object({
      name             = string
      category         = string
      owner            = string
      provider         = string
      version          = string
      configuration    = map(string)
      input_artifacts  = optional(list(string), [])
      output_artifacts = optional(list(string), [])
      run_order        = optional(number, 1)
    }))
  }))
  default = []
}

variable "connection_arn" {
  description = "CodeStar connection ARN for GitHub/Bitbucket"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# CodeDeploy Configuration
# -----------------------------------------------------------------------------

variable "compute_platform" {
  description = "Compute platform (Server, Lambda, or ECS)"
  type        = string
  default     = "Server"

  validation {
    condition     = contains(["Server", "Lambda", "ECS"], var.compute_platform)
    error_message = "compute_platform must be one of: Server, Lambda, ECS"
  }
}

variable "ec2_tag_filters" {
  description = "EC2 tag filters for deployment target"
  type = list(object({
    key   = string
    type  = string
    value = string
  }))
  default = []
}

variable "autoscaling_groups" {
  description = "Auto Scaling group names for deployment"
  type        = list(string)
  default     = []
}

variable "ecs_service" {
  description = "ECS service deployment target"
  type = object({
    cluster_name = string
    service_name = string
  })
  default = null
}

variable "target_group_pair" {
  description = "Blue/green deployment target group pair configuration"
  type = object({
    prod_target_group = string
    test_target_group = string
    prod_listener_arn = string
    test_listener_arn = optional(string)
  })
  default = null
}

variable "trigger_sns_topic_arn" {
  description = "SNS topic ARN for deployment notifications"
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Shared Configuration
# -----------------------------------------------------------------------------

variable "kms_key_arn" {
  description = "Shared KMS key ARN for encryption"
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
