# =============================================================================
# EKS Starter Tier Example
# =============================================================================
# Deploys an EKS cluster with starter tier configuration:
# - Public API endpoint
# - Single managed node group (t3.medium, 2 nodes)
# - Core addons (vpc-cni, coredns, kube-proxy)
# - No Fargate, no VPC endpoints
#
# Estimated cost: ~$150/month (EKS control plane + 2x t3.medium)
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
  default     = "dev"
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
  tier        = "starter"

  tags = {
    Example = "eks-starter"
  }
}

# -----------------------------------------------------------------------------
# Kubernetes (EKS)
# -----------------------------------------------------------------------------

module "kubernetes" {
  source = "../../compositions/kubernetes-tier"

  name        = var.name
  environment = var.environment
  tier        = "starter"

  kubernetes_version  = "1.36"
  public_access_cidrs = var.admin_cidrs

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids

  tags = {
    Example = "eks-starter"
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

output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "config" {
  description = "Resolved kubernetes tier configuration"
  value       = module.kubernetes.config
}
