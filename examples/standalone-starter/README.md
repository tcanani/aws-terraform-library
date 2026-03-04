# Standalone Web App - Starter Tier

Minimal web application setup for development environments. Uses the starter tier with Auto Scaling Group and Aurora database, but disables cache to keep costs low.

## What's Included

- VPC with public and private subnets
- ALB with Auto Scaling Group (single AZ NAT)
- Aurora PostgreSQL database (minimal instance)
- Security groups for ALB and application
- Nginx installed via user data with health check endpoint

## What's Disabled (to save cost)

- No ElastiCache Redis (cache disabled)
- No CloudWatch alarms/dashboard
- No HTTPS (HTTP only)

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

~$200/month
