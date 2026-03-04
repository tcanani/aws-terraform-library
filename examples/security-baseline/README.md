# Security Baseline

Deploys a comprehensive security monitoring composition for a single AWS account, enabling GuardDuty, CloudTrail, Security Hub, and AWS Config rules.

## What's Included

- Account baseline (alias, default EBS encryption, S3 public access block, IMDSv2)
- GuardDuty threat detection
- CloudTrail audit logging with S3 storage
- Security Hub for centralized security findings
- AWS Config rules for compliance monitoring
- Optional KMS encryption for CloudTrail logs
- Optional SNS notifications for security alerts

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured with sufficient permissions (IAM, GuardDuty, CloudTrail, Security Hub, Config)
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard (default). Supports starter, standard, and enterprise tiers.

## Estimated Cost

~$5-30/month (varies by CloudTrail event volume and Config rule evaluations)
