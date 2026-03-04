# VPC Basic

Demonstrates the VPC and NAT Gateway modules with tier-based configuration. Creates a VPC with public, private, and data subnets, plus a NAT Gateway for private subnet internet access.

## What's Included

- VPC with public, private, and data subnets
- NAT Gateway for private subnet outbound traffic
- Route tables for each subnet tier
- Optional VPC flow logs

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

Starter (default). Supports basic, starter, standard, and enterprise tiers.

## Estimated Cost

~$35-100/month (NAT Gateway hourly charge + data processing; VPC itself is free)
