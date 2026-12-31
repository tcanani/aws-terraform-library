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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/multi-account-foundation?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/multi-account-foundation?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Organization/company name prefix | `string` | n/a | yes |
| accounts | Map of accounts to create in the organization | <pre>map(object({<br/>    email             = string<br/>    ou_name           = optional(string)<br/>    close_on_deletion = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| cloudtrail_kms_key_id | KMS key ARN for CloudTrail encryption | `string` | `null` | no |
| custom_scps | Custom service control policies | <pre>map(object({<br/>    description = optional(string, "")<br/>    content     = string<br/>    target_ids  = list(string)<br/>  }))</pre> | `{}` | no |
| ebs_kms_key_id | KMS key ARN for default EBS encryption | `string` | `null` | no |
| enable_security_hub_aggregation | Enable Security Hub with organization admin and cross-region aggregation | `bool` | `false` | no |
| enable_sso | Enable SSO permission sets | `bool` | `false` | no |
| guardduty_admin_account_id | Account ID for delegated GuardDuty administrator | `string` | `null` | no |
| guardduty_member_account_ids | Map of member account IDs to emails for GuardDuty | `map(string)` | `{}` | no |
| security_account_alias | Account alias for the security account (or management account if standalone) | `string` | `null` | no |
| security_hub_admin_account_id | AWS account ID to designate as Security Hub admin | `string` | `null` | no |
| sns_topic_arn | SNS topic ARN for security notifications | `string` | `null` | no |
| sso_instance_arn | ARN of the SSO instance (required if enable_sso is true) | `string` | `null` | no |
| sso_permission_sets | Map of SSO permission sets to create | <pre>map(object({<br/>    description         = optional(string)<br/>    session_duration    = optional(string)<br/>    managed_policy_arns = optional(list(string), [])<br/>    inline_policy       = optional(string)<br/>    account_assignments = optional(list(object({<br/>      account_id     = string<br/>      principal_type = optional(string, "GROUP")<br/>      principal_id   = string<br/>    })), [])<br/>  }))</pre> | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |

## Outputs

| Name | Description |
|------|-------------|
| account_ids | Map of account names to their IDs |
| cloudtrail_arn | CloudTrail trail ARN |
| cloudtrail_s3_bucket_name | CloudTrail S3 bucket name |
| config | Resolved configuration summary |
| guardduty_detector_id | GuardDuty detector ID |
| master_account_id | Master account ID |
| organization_arn | Organization ARN |
| organization_id | Organization ID |
| organizational_unit_ids | Map of OU names to their IDs |
| root_id | Organization root ID |
| security_hub_arn | Security Hub ARN |
| sso_permission_set_arns | Map of SSO permission set names to ARNs |
<!-- END_TF_DOCS -->
