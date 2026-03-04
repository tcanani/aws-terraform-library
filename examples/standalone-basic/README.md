# Standalone Web App - Basic Tier

Entry-level web application setup for personal projects, blogs, and small websites. Uses a standalone EC2 instance in a public subnet with an Elastic IP -- no Auto Scaling Group, no NAT Gateway.

## What's Included

- VPC with 2 AZs and public subnets only (no NAT Gateway)
- ALB with a single t3.micro EC2 instance and EIP
- Security groups for ALB and application
- Nginx installed via user data with health check endpoint

## What's Disabled (to save cost)

- No NAT Gateway
- No RDS Aurora database
- No ElastiCache Redis
- No CloudWatch alarms/dashboard
- No VPC flow logs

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

Basic

## Estimated Cost

~$35-45/month
