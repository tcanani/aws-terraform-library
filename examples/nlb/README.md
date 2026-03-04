# Network Load Balancer

Deploys an internet-facing Network Load Balancer with TCP and optional TLS listeners, and two target groups for TCP (port 80) and TLS (port 443) traffic.

## What's Included

- Internet-facing Network Load Balancer
- TCP target group (port 80, IP target type)
- TLS target group (port 443, IP target type)
- TCP listener on port 80
- Optional TLS listener on port 443 (requires ACM certificate)

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- An existing VPC and public subnets (passed via variables)
- Optional: ACM certificate ARN for TLS listener

## Usage

```bash
terraform init
terraform plan -var="vpc_id=vpc-xxx" -var='subnet_ids=["subnet-xxx","subnet-yyy"]'
terraform apply -var="vpc_id=vpc-xxx" -var='subnet_ids=["subnet-xxx","subnet-yyy"]'
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$20-30/month (NLB hourly charge + LCU usage). Varies by traffic volume.
