# GitLab CI OIDC Role for AWS
# Usage: terraform apply -var="gitlab_group=mygroup" -var="gitlab_project=myproject"
# For self-hosted: add -var="gitlab_url=https://gitlab.example.com"

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "gitlab_group" {
  description = "GitLab group or namespace"
  type        = string
}

variable "gitlab_project" {
  description = "GitLab project name"
  type        = string
}

variable "gitlab_url" {
  description = "GitLab instance URL (for self-hosted; defaults to gitlab.com)"
  type        = string
  default     = "https://gitlab.com"
}

variable "role_name" {
  description = "Name of the IAM role for GitLab CI"
  type        = string
  default     = "gitlab-ci-deploy"
}

# -----------------------------------------------------------------------------
# OIDC Provider (create once per account)
# -----------------------------------------------------------------------------

resource "aws_iam_openid_connect_provider" "gitlab" {
  url             = var.gitlab_url
  client_id_list  = [var.gitlab_url]
  thumbprint_list = ["ffffffffffffffffffffffffffffffffffffffff"]
}

# -----------------------------------------------------------------------------
# Deploy Role
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "gitlab_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.gitlab.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${trimprefix(var.gitlab_url, "https://")}:aud"
      values   = [var.gitlab_url]
    }

    condition {
      test     = "StringLike"
      variable = "${trimprefix(var.gitlab_url, "https://")}:sub"
      values   = ["project_path:${var.gitlab_group}/${var.gitlab_project}:*"]
    }
  }
}

resource "aws_iam_role" "gitlab_ci" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.gitlab_trust.json

  # Attach deployment-specific policies as needed:
  # - AmazonECS_FullAccess (for ECS deployments)
  # - AmazonEKSClusterPolicy (for EKS deployments)
  # - AWSLambda_FullAccess (for Lambda deployments)
  # - Custom policy for Terraform state access
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "role_arn" {
  description = "ARN of the GitLab CI deploy role"
  value       = aws_iam_role.gitlab_ci.arn
}

output "oidc_provider_arn" {
  description = "ARN of the GitLab OIDC provider"
  value       = aws_iam_openid_connect_provider.gitlab.arn
}
