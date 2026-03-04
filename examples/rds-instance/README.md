# RDS PostgreSQL Instance

Deploys a standalone RDS PostgreSQL 16 instance with Multi-AZ support, managed credentials via Secrets Manager, encryption at rest, and automated backups.

## What's Included

- RDS PostgreSQL 16 instance with configurable instance class
- Master password managed by AWS Secrets Manager
- Storage encryption at rest
- Automated backups with 7-day retention
- CloudWatch log exports (PostgreSQL and upgrade logs)
- Configurable maintenance and backup windows

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- Existing VPC with data subnets (`subnet_ids`)
- Existing security group(s) allowing database access (`security_group_ids`)

## Usage

```bash
terraform init
terraform plan -var="subnet_ids=[\"subnet-abc123\",\"subnet-def456\"]" -var="security_group_ids=[\"sg-abc123\"]"
terraform apply
```

## Tier

Standard (default). Supports basic, starter, standard, and enterprise tiers.

## Estimated Cost

~$30-150/month (varies by instance class and tier)
