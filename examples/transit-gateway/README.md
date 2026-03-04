# Transit Gateway

Demonstrates a Transit Gateway connecting two VPCs (shared services and workload). Creates both VPCs with the VPC module, then connects them via Transit Gateway with automatic route table association and propagation.

## What's Included

- Shared services VPC (10.0.0.0/16) with 2 AZs
- Workload VPC (10.1.0.0/16) with 2 AZs
- Transit Gateway with both VPCs attached
- Automatic route table association and propagation
- Optional cross-account sharing via RAM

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

Standard (default). Supports starter, standard, and enterprise tiers.

## Estimated Cost

~$75-150/month (Transit Gateway hourly charge + data processing fees per GB)
