# Security Baseline Composition

Combines account-level security best practices, GuardDuty threat detection, and CloudTrail audit logging into a complete security foundation.

## What's Included

- **Account Baseline** — IAM password policy, default EBS encryption, S3 public access block, IMDSv2 enforcement
- **GuardDuty** — Threat detection with optional organization delegation
- **CloudTrail** — Audit logging with S3 storage and optional CloudWatch integration

## Usage

### Standalone Account

```hcl
module "security" {
  source = "path/to/compositions/security-baseline"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  account_alias   = "mycompany-prod"
  sns_topic_arn   = module.alerts.topic_arn
}
```

### Organization Security Account

```hcl
module "security" {
  source = "path/to/compositions/security-baseline"

  name        = "mycompany"
  environment = "production"
  tier        = "enterprise"

  account_alias              = "mycompany-security"
  guardduty_is_org_admin     = true
  guardduty_admin_account_id = "123456789012"
  cloudtrail_is_org_trail    = true
  cloudtrail_kms_key_id      = module.kms.key_arn
  ebs_kms_key_id             = module.kms.key_arn
  sns_topic_arn              = module.alerts.topic_arn
}
```

## Tier Defaults

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Password Min Length | 14 | 14 | 16 |
| Password Max Age | Never | 90 days | 60 days |
| GuardDuty S3 Protection | No | Yes | Yes |
| GuardDuty Malware Scan | No | No | Yes |
| CloudTrail Multi-Region | No | Yes | Yes |
| CloudTrail CloudWatch | No | Yes | Yes |
| CloudTrail Insights | No | Yes | Yes |
| S3 Log Retention | 90 days | 365 days | 730 days |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
