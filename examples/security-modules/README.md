# Security Modules

Demonstrates KMS, ACM, and WAF modules working together. Creates a KMS encryption key, provisions a TLS certificate via ACM with DNS validation, and deploys a WAF Web ACL with managed rules to protect an ALB.

## What's Included

- KMS key with alias for resource encryption
- ACM certificate with wildcard subdomain and automatic DNS validation via Route 53
- WAF Web ACL with managed rules (common rules, known bad inputs, SQL injection, rate limiting)
- WAF association with an existing ALB

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- A Route 53 hosted zone (`zone_id`)
- A registered domain name (`domain_name`)
- An existing ALB ARN (`alb_arn`) to associate with WAF

## Usage

```bash
terraform init
terraform plan -var="domain_name=example.com" -var="zone_id=Z1234567890" -var="alb_arn=arn:aws:elasticloadbalancing:..."
terraform apply
```

## Tier

Standard (default). Supports starter, standard, and enterprise tiers.

## Estimated Cost

~$10-50/month (WAF base fee + per-rule charges; KMS $1/month; ACM is free for public certificates)
