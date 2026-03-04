# EKS Standard

Deploys an EKS cluster with standard tier configuration, including a full VPC network stack. Provisions a managed node group with autoscaling, full control plane logging, secrets encryption, and VPC endpoints for private connectivity.

## What's Included

- VPC with public and private subnets (via network-stack composition)
- EKS cluster with public + private API endpoints
- Managed node group (2-6 nodes, t3.large/m5.large)
- Full control plane logging
- Secrets encryption with KMS
- EBS CSI driver addon
- VPC endpoints for private connectivity
- OIDC provider for IRSA (IAM Roles for Service Accounts)

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)

## Usage

```bash
terraform init
terraform plan
terraform apply

# Configure kubectl:
aws eks update-kubeconfig --name $(terraform output -raw cluster_name) --region us-east-1
```

## Tier

Standard

## Estimated Cost

~$350/month (EKS control plane $73 + 2x t3.large ~$120 + VPC endpoints ~$22 + NAT Gateway ~$45)
