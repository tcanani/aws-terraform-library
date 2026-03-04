# Kubernetes Tier (Enterprise)

Deploys a fully private enterprise EKS cluster with managed node groups, Fargate profiles, VPC endpoints, full control plane logging, and secrets encryption.

## What's Included

- VPC with enterprise network stack (per-AZ NAT Gateways)
- EKS cluster with private-only API endpoint
- Managed node groups (m5.xlarge/c5.xlarge, 3-10 nodes)
- Fargate profile for kube-system and monitoring namespaces
- All EKS addons including EBS CSI driver
- VPC endpoints for fully private cluster operation

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Enterprise

## Estimated Cost

~$600/month (EKS control plane + 3x m5.xlarge + VPC endpoints + Fargate)
