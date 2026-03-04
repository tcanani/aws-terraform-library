# Standalone Web App - Standard Tier

Production-ready web application with Multi-AZ high availability, HTTPS, Aurora database, ElastiCache Redis, automated backups, and alarm notifications.

## What's Included

- VPC with Multi-AZ subnets and NAT Gateway
- ALB with HTTPS and Auto Scaling Group
- Aurora PostgreSQL database
- ElastiCache Redis
- CloudWatch observability (alarms + dashboard)
- SNS topic for alarm email notifications
- AWS Backup vault with automated backup plan
- Nginx installed via user data with health check endpoint

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- ACM certificate ARN for HTTPS (`certificate_arn`)
- Optionally, an email address for alarm notifications (`alarm_email`)

## Usage

```bash
terraform init
terraform plan -var="certificate_arn=arn:aws:acm:us-east-1:123456789012:certificate/..."
terraform apply
```

## Tier

Standard

## Estimated Cost

~$650/month
