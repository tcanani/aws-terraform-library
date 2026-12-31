# =============================================================================
# Example: EKS with the security options turned on
# =============================================================================
# Uses relative sources, so it runs from a clone without registry access.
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

variable "admin_role_arn" {
  description = "IAM role that administers the cluster"
  type        = string
}

variable "admin_cidrs" {
  description = "Networks allowed to reach the Kubernetes API"
  type        = list(string)

  validation {
    condition     = length(var.admin_cidrs) > 0 && !contains(var.admin_cidrs, "0.0.0.0/0")
    error_message = "admin_cidrs must list specific networks, not the whole internet"
  }
}

module "network" {
  source = "../../compositions/network-stack"

  name        = var.name
  environment = "dev"
  tier        = "starter"
}

module "kubernetes" {
  source = "../../compositions/kubernetes-tier"

  name        = var.name
  environment = "dev"
  tier        = "starter"

  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids

  # Used by the S3 gateway endpoint in the tiers that create VPC endpoints.
  route_table_ids = module.network.private_route_table_ids

  kubernetes_version = "1.36"
  support_type       = "STANDARD"

  endpoint_public_access  = true
  endpoint_private_access = true
  public_access_cidrs     = var.admin_cidrs

  authentication_mode                         = "API"
  bootstrap_cluster_creator_admin_permissions = false
  access_entries = {
    admin = {
      principal_arn = var.admin_role_arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          cluster_wide = true
        }
      }
    }
  }

  # The starter tier does not install the EBS CSI driver.
  ebs_csi_irsa = false

  require_imdsv2            = true
  enable_network_policy     = true
  enable_pod_identity_agent = true
}

module "app_identity" {
  source = "../../modules/regional/compute/eks-pod-identity"

  name        = var.name
  environment = "dev"

  cluster_arn               = module.kubernetes.cluster_arn
  service_account_namespace = "myapp"
  service_account_name      = "api"
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.kubernetes.cluster_name
}

output "app_role_arn" {
  description = "IAM role of the application ServiceAccount"
  value       = module.app_identity.arn
}
