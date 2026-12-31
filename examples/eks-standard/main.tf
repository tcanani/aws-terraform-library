# =============================================================================
# EKS Standard Tier Example
# =============================================================================
# Deploys an EKS cluster with standard tier configuration:
# - Public + private API endpoints
# - Managed node group (t3.large/m5.large, 2-6 nodes)
# - Full control plane logging
# - Secrets encryption
# - EBS CSI driver addon
# - VPC endpoints for private connectivity
#
# Estimated cost: ~$350/month (EKS control plane + 2x t3.large + VPC endpoints)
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

variable "admin_cidrs" {
  description = "Networks allowed to reach the Kubernetes API"
  type        = list(string)
}

# -----------------------------------------------------------------------------
# Network (required for EKS)
# -----------------------------------------------------------------------------

module "network" {
  source = "../../compositions/network-stack"

  name        = var.name
  environment = var.environment
  tier        = "standard"

  tags = {
    Example = "eks-standard"
  }
}

# -----------------------------------------------------------------------------
# Kubernetes (EKS) with VPC Endpoints
# -----------------------------------------------------------------------------

module "kubernetes" {
  source = "../../compositions/kubernetes-tier"

  name        = var.name
  environment = var.environment
  tier        = "standard"

  kubernetes_version  = "1.36"
  public_access_cidrs = var.admin_cidrs

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids

  # Standard tier enables VPC endpoints by default, but we can be explicit
  enable_vpc_endpoints = true

  tags = {
    Example = "eks-standard"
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
  description = "EKS cluster API server endpoint"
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

output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "config" {
  description = "Resolved kubernetes tier configuration"
  value       = module.kubernetes.config
}
