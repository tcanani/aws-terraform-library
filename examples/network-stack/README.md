# Network Stack

Deploys a complete network infrastructure for a web application: VPC, NAT Gateway, security groups (ALB, app, database, cache), Application Load Balancer, target group, and Auto Scaling Group with Nginx.

## What's Included

- VPC with public, private, and data subnets
- NAT Gateway for private subnet internet access
- Security groups: ALB (public), app (port 8080), database (PostgreSQL), cache (Redis)
- Application Load Balancer with optional HTTPS
- Target group with /health health check
- Auto Scaling Group running Nginx on port 8080
- CPU stress endpoint for testing auto-scaling

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- Optional: ACM certificate ARN for HTTPS

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$150-200/month (NAT Gateway, ALB, EC2 instances). Varies by tier and instance count.
