# =============================================================================
# Kubernetes Tier - Enterprise Example
# =============================================================================
# Deploys a full enterprise EKS setup:
# - Private-only API endpoint (no public access)
# - Managed node groups (m5.xlarge/c5.xlarge, 3-10 nodes)
# - Fargate profile for kube-system workloads
# - Full control plane logging + secrets encryption
# - All EKS addons including EBS CSI driver
# - VPC endpoints for fully private cluster operation
#
# Estimated cost: ~$600/month (EKS + 3x m5.xlarge + VPC endpoints + Fargate)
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

# -----------------------------------------------------------------------------
# Network (enterprise tier with per-AZ NAT)
# -----------------------------------------------------------------------------

module "network" {
  source  = "app.terraform.io/canani/composition-network-stack/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = "enterprise"

  tags = {
    Example = "kubernetes-tier-enterprise"
  }
}

# -----------------------------------------------------------------------------
# Kubernetes (EKS) - Enterprise Tier
# -----------------------------------------------------------------------------

module "kubernetes" {
  source  = "app.terraform.io/canani/composition-kubernetes-tier/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = "enterprise"

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids

  # Enterprise defaults: private-only endpoint, Fargate, VPC endpoints
  # All are set by the tier, but we can override here if needed:
  # enable_fargate       = true
  # enable_vpc_endpoints = true

  # Custom Fargate selectors (in addition to default kube-system)
  fargate_selectors = [
    { namespace = "kube-system", labels = null },
    { namespace = "monitoring", labels = null },
  ]

  tags = {
    Example = "kubernetes-tier-enterprise"
  }
}

# -----------------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------------

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.kubernetes.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API server endpoint (private)"
  value       = module.kubernetes.cluster_endpoint
}

output "cluster_certificate_authority" {
  description = "Base64 encoded certificate authority data"
  value       = module.kubernetes.cluster_certificate_authority
  sensitive   = true
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA"
  value       = module.kubernetes.oidc_provider_arn
}

output "node_group_arn" {
  description = "EKS managed node group ARN"
  value       = module.kubernetes.node_group_arn
}

output "fargate_profile_arn" {
  description = "EKS Fargate profile ARN"
  value       = module.kubernetes.fargate_profile_arn
}

output "vpc_endpoint_ids" {
  description = "VPC endpoint configuration"
  value       = module.kubernetes.vpc_endpoint_ids
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "config" {
  description = "Resolved kubernetes tier configuration"
  value       = module.kubernetes.config
}
