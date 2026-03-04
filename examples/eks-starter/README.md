# EKS Starter

Deploys an EKS cluster with starter tier configuration, including a public API endpoint, a single managed node group (2x t3.medium), and core addons (vpc-cni, coredns, kube-proxy).

## What's Included

- VPC with network stack (starter tier)
- EKS cluster with public API endpoint
- Managed node group (t3.medium, 2 nodes)
- Core EKS addons (vpc-cni, coredns, kube-proxy)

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

Starter

## Estimated Cost

~$150/month (EKS control plane + 2x t3.medium)
