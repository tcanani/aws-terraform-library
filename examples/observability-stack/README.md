# Observability Stack

Deploys a complete CloudWatch observability setup with log groups, metric alarms, and a unified dashboard for monitoring ALB, EC2/ASG, and RDS resources.

## What's Included

- CloudWatch Log Groups (application, ALB, ECS)
- Metric filter for error count on application logs
- CloudWatch Alarms for ALB (5xx errors, response time, unhealthy hosts)
- CloudWatch Alarms for EC2/ASG (CPU high/low thresholds)
- CloudWatch Alarms for RDS (CPU, memory, connections)
- Unified CloudWatch Dashboard with ALB, EC2, and RDS panels
- Optional SNS integration for alarm notifications

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- Existing ALB, ASG, and RDS cluster identifiers (for alarm and dashboard configuration)

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$5-15/month (CloudWatch logs ingestion, dashboard, alarms). Varies by log volume and number of metrics.
