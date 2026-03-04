# Multi-Account Foundation (Standard)

Sets up an AWS Organization with multiple accounts, organizational units, security baseline, GuardDuty, and CloudTrail. Ideal for companies that need account separation for security and compliance.

## What's Included

- AWS Organization with OUs (security, shared, workloads)
- Four member accounts (security, shared, workload-dev, workload-prod)
- GuardDuty threat detection
- CloudTrail audit logging
- Optional SSO permission sets (commented out)
- Optional Security Hub aggregation (commented out)

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured with management account access
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- Unique email addresses for each AWS account

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard

## Estimated Cost

~$50-100/month (CloudTrail, GuardDuty per account). Varies based on number of accounts and event volume.
