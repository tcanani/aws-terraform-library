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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/security-baseline?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/security-baseline?ref=main"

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
| name | Name prefix for all resources | `string` | n/a | yes |
| account_alias | AWS account alias for IAM sign-in URL | `string` | `null` | no |
| cloudtrail_is_org_trail | Create organization-wide trail | `bool` | `false` | no |
| cloudtrail_kms_key_id | KMS key ARN for CloudTrail encryption | `string` | `null` | no |
| cloudtrail_s3_bucket_name | Existing S3 bucket for CloudTrail (creates new if null) | `string` | `null` | no |
| config_managed_rules | List of AWS Config managed rules | <pre>list(object({<br/>    name                        = string<br/>    source_identifier           = string<br/>    input_parameters            = optional(string)<br/>    maximum_execution_frequency = optional(string)<br/>  }))</pre> | `null` | no |
| config_s3_bucket_name | S3 bucket name for AWS Config delivery channel (required if enable_config_rules is true) | `string` | `null` | no |
| create_cloudtrail | Enable CloudTrail | `bool` | `true` | no |
| create_guardduty | Enable GuardDuty | `bool` | `true` | no |
| ebs_kms_key_id | KMS key ARN for default EBS encryption | `string` | `null` | no |
| enable_config_rules | Enable AWS Config with managed rules | `bool` | `false` | no |
| enable_security_hub | Enable AWS Security Hub | `bool` | `false` | no |
| guardduty_admin_account_id | Account ID for GuardDuty delegated admin | `string` | `null` | no |
| guardduty_is_org_admin | Register as GuardDuty organization admin | `bool` | `false` | no |
| guardduty_member_account_ids | Map of member account IDs to emails for GuardDuty | `map(string)` | `{}` | no |
| security_hub_standards | List of Security Hub standard ARN suffixes to enable | `list(string)` | `null` | no |
| sns_topic_arn | SNS topic ARN for security notifications | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |

## Outputs

| Name | Description |
|------|-------------|
| account_alias | AWS account alias |
| cloudtrail_arn | CloudTrail trail ARN |
| cloudtrail_log_group_name | CloudTrail CloudWatch log group name |
| cloudtrail_s3_bucket_name | CloudTrail S3 bucket name |
| config | Resolved configuration for this security baseline |
| config_rules_config | AWS Config resolved configuration |
| config_rules_id | Config recorder ID |
| ebs_encryption_enabled | Whether default EBS encryption is enabled |
| guardduty_detector_arn | GuardDuty detector ARN |
| guardduty_detector_id | GuardDuty detector ID |
| imdsv2_enforced | Whether IMDSv2 is enforced |
| s3_public_access_blocked | Whether S3 account-level public access is blocked |
| security_hub_arn | Security Hub ARN |
| security_hub_id | Security Hub account ID |
<!-- END_TF_DOCS -->
