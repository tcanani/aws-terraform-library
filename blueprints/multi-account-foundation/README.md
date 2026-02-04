# Multi-Account Foundation Blueprint

Complete AWS Organizations setup with security baselines applied to the management account. Designed to be the first thing deployed in a multi-account strategy.

## What's Included

- **AWS Organizations** — OUs, member accounts, SCPs (deny leave org, deny root access)
- **Account Baseline** — IAM password policy, EBS encryption, S3 public access block, IMDSv2
- **GuardDuty** — Threat detection with organization delegation
- **CloudTrail** — Organization-wide audit trail with S3 storage and CloudWatch integration

## Usage

### Standard Multi-Account

```hcl
module "foundation" {
  source = "path/to/blueprints/multi-account-foundation"

  name        = "mycompany"
  environment = "production"
  tier        = "standard"

  security_account_alias = "mycompany-management"

  accounts = {
    security = {
      email   = "aws-security@mycompany.com"
      ou_name = "security"
    }
    shared = {
      email   = "aws-shared@mycompany.com"
      ou_name = "shared"
    }
    workload-dev = {
      email   = "aws-dev@mycompany.com"
      ou_name = "workloads"
    }
    workload-prod = {
      email   = "aws-prod@mycompany.com"
      ou_name = "workloads"
    }
  }

  sns_topic_arn = aws_sns_topic.alerts.arn
}
```

### Enterprise with KMS and Delegated Admin

```hcl
module "foundation" {
  source = "path/to/blueprints/multi-account-foundation"

  name        = "mycompany"
  environment = "production"
  tier        = "enterprise"

  security_account_alias     = "mycompany-management"
  guardduty_admin_account_id = "123456789012"
  cloudtrail_kms_key_id      = module.kms.key_arn
  ebs_kms_key_id             = module.kms.key_arn

  accounts = {
    security = {
      email   = "aws-security@mycompany.com"
      ou_name = "security"
    }
    shared = {
      email   = "aws-shared@mycompany.com"
      ou_name = "shared"
    }
    workload-dev = {
      email   = "aws-dev@mycompany.com"
      ou_name = "workloads"
    }
    workload-staging = {
      email   = "aws-staging@mycompany.com"
      ou_name = "workloads"
    }
    workload-prod = {
      email   = "aws-prod@mycompany.com"
      ou_name = "workloads"
    }
    sandbox = {
      email   = "aws-sandbox@mycompany.com"
      ou_name = "sandbox"
    }
  }

  guardduty_member_account_ids = {
    "111111111111" = "aws-security@mycompany.com"
    "222222222222" = "aws-shared@mycompany.com"
    "333333333333" = "aws-dev@mycompany.com"
    "444444444444" = "aws-prod@mycompany.com"
  }

  sns_topic_arn = aws_sns_topic.alerts.arn
}
```

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                       AWS Organizations (Root)                               │
│                                                                             │
│  ┌─── Management Account ──────────────────────────────────────────────┐  │
│  │  • Organizations Admin                                               │  │
│  │  • CloudTrail (org trail)                                            │  │
│  │  • GuardDuty Admin (or delegated)                                    │  │
│  │  • Account Baseline (password policy, EBS encryption, etc.)          │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌─── Security OU ──────┐  ┌─── Shared OU ──────┐                        │
│  │  Security Account     │  │  Shared Account     │                        │
│  │  • GuardDuty Admin    │  │  • Transit Gateway   │                        │
│  │  • Security Hub       │  │  • Route53            │                        │
│  └───────────────────────┘  └─────────────────────┘                        │
│                                                                             │
│  ┌─── Workloads OU ────────────────────────────────────────────────────┐  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐                          │  │
│  │  │   Dev    │  │ Staging  │  │   Prod   │                          │  │
│  │  └──────────┘  └──────────┘  └──────────┘                          │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌─── SCPs Applied ────────────────────────────────────────────────────┐  │
│  │  • Deny Leave Organization (all accounts)                            │  │
│  │  • Deny Root Access (member accounts) [standard+]                    │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Deployment Order

1. **Deploy this blueprint** in the management account (creates org + security)
2. **Apply security-baseline** to each member account (via assume-role)
3. **Deploy workloads** using standalone-web-app blueprint in workload accounts

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Organization name | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| tier | Preset tier | `string` | `"standard"` | no |
| accounts | Accounts to create | `map(object)` | `{}` | no |
| custom_scps | Custom SCPs | `map(object)` | `{}` | no |
| security_account_alias | Account alias | `string` | `null` | no |
| guardduty_admin_account_id | Delegated admin | `string` | `null` | no |
| cloudtrail_kms_key_id | KMS for CloudTrail | `string` | `null` | no |
| ebs_kms_key_id | KMS for EBS | `string` | `null` | no |
| sns_topic_arn | SNS for alerts | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| organization_id | Organization ID |
| organizational_unit_ids | Map of OU names to IDs |
| account_ids | Map of account names to IDs |
| guardduty_detector_id | GuardDuty detector ID |
| cloudtrail_arn | CloudTrail ARN |
| cloudtrail_s3_bucket_name | CloudTrail S3 bucket |
| config | Resolved configuration summary |
