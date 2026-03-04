# EFS

Deploys an EFS file system with mount targets across multiple availability zones and an access point configured for container workloads. Includes encryption at rest and lifecycle policies for cost optimization.

## What's Included

- EFS file system with encryption at rest
- Mount targets in specified subnets (one per AZ)
- Security group for NFS access control
- Access point with POSIX user/group permissions
- Lifecycle policies for automatic transition to Infrequent Access storage

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- An existing VPC with subnets for mount targets

## Usage

```bash
terraform init
terraform plan -var="vpc_id=vpc-xxx" \
               -var='subnet_ids=["subnet-aaa","subnet-bbb"]'
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$5-30/month (EFS Standard $0.30/GB, Infrequent Access $0.025/GB, varies by storage used)
