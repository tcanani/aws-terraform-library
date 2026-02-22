# =============================================================================
# CI/CD Pipeline for ECS Deployment
# =============================================================================
# Creates a CodePipeline that:
# - Sources from a CodeStar Connection (GitHub/Bitbucket)
# - Builds a Docker image with CodeBuild
# - Deploys to ECS with CodeDeploy (blue/green for standard+ tiers)
#
# Prerequisites:
# - An existing ECS cluster and service (from container-tier composition)
# - A CodeStar Connection ARN (created via AWS Console for GitHub/Bitbucket)
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "tier" {
  description = "Infrastructure tier"
  type        = string
  default     = "standard"
}

variable "connection_arn" {
  description = "CodeStar connection ARN for GitHub/Bitbucket source"
  type        = string
}

variable "source_repo" {
  description = "Source repository (e.g., myorg/myrepo)"
  type        = string
}

variable "source_branch" {
  description = "Source branch to track"
  type        = string
  default     = "main"
}

variable "cluster_name" {
  description = "ECS cluster name for deployment target"
  type        = string
}

variable "service_name" {
  description = "ECS service name for deployment target"
  type        = string
}

# -----------------------------------------------------------------------------
# CI/CD Stack
# -----------------------------------------------------------------------------

module "cicd" {
  source  = "app.terraform.io/canani/composition-ci-cd-stack/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  # CodeBuild: Docker build configuration
  source_type = "CODEPIPELINE"
  build_image = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"

  environment_variables = [
    {
      name  = "ECR_REPOSITORY"
      value = "${var.name}-${var.environment}"
      type  = "PLAINTEXT"
    },
    {
      name  = "CONTAINER_NAME"
      value = "app"
      type  = "PLAINTEXT"
    },
  ]

  # CodePipeline: Source -> Build -> Deploy
  connection_arn = var.connection_arn

  stages = [
    {
      name = "Source"
      actions = [{
        name             = "Source"
        category         = "Source"
        owner            = "AWS"
        provider         = "CodeStarSourceConnection"
        version          = "1"
        output_artifacts = ["source_output"]
        configuration = {
          ConnectionArn    = var.connection_arn
          FullRepositoryId = var.source_repo
          BranchName       = var.source_branch
        }
      }]
    },
    {
      name = "Build"
      actions = [{
        name             = "Build"
        category         = "Build"
        owner            = "AWS"
        provider         = "CodeBuild"
        version          = "1"
        input_artifacts  = ["source_output"]
        output_artifacts = ["build_output"]
        configuration = {
          ProjectName = "${var.name}-${var.environment}"
        }
      }]
    },
    {
      name = "Deploy"
      actions = [{
        name            = "Deploy"
        category        = "Deploy"
        owner           = "AWS"
        provider        = "ECS"
        version         = "1"
        input_artifacts = ["build_output"]
        configuration = {
          ClusterName = var.cluster_name
          ServiceName = var.service_name
          FileName    = "imagedefinitions.json"
        }
      }]
    },
  ]

  # CodeDeploy: ECS deployment target (enabled for standard+ tiers)
  compute_platform = "ECS"
  ecs_service = {
    cluster_name = var.cluster_name
    service_name = var.service_name
  }

  tags = {
    Example = "ci-cd-ecs"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "pipeline_name" {
  description = "CodePipeline pipeline name"
  value       = module.cicd.pipeline_name
}

output "pipeline_arn" {
  description = "CodePipeline pipeline ARN"
  value       = module.cicd.pipeline_arn
}

output "codebuild_project_name" {
  description = "CodeBuild project name"
  value       = module.cicd.codebuild_project_name
}

output "codedeploy_app_name" {
  description = "CodeDeploy application name"
  value       = module.cicd.codedeploy_app_name
}

output "config" {
  description = "Resolved CI/CD stack configuration"
  value       = module.cicd.config
}
