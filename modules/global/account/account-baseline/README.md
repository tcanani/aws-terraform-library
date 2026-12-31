# Account Baseline Module

Applies account-level security best practices to an AWS account.

## Features

- IAM password policy with tier-based complexity
- Default EBS encryption with optional KMS key
- S3 account-level public access block
- IMDSv2 enforcement for new EC2 instances
- Account alias for IAM sign-in URL

## Usage

```hcl
module "baseline" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/account/account-baseline?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  account_alias = "mycompany-prod"
  ebs_kms_key_id = module.kms.key_arn
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Password Min Length | 14 | 14 | 16 |
| Password Max Age | Never | 90 days | 60 days |
| Password Reuse Prevention | 5 | 12 | 24 |
| IMDSv2 Enforced | Yes | Yes | Yes |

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
| create_password_policy | Create IAM password policy | `bool` | `true` | no |
| ebs_kms_key_id | KMS key ID for default EBS encryption | `string` | `null` | no |
| enable_ebs_encryption | Enable default EBS encryption | `bool` | `true` | no |
| enable_s3_public_access_block | Enable S3 account-level public access block | `bool` | `true` | no |
| enforce_imdsv2 | Set account-level default to require IMDSv2 for new EC2 instances | `bool` | `null` | no |
| password_max_age | Maximum password age in days (0 = never expires) | `number` | `null` | no |
| password_min_length | Minimum password length | `number` | `null` | no |
| password_require_lowercase | Require lowercase letters | `bool` | `true` | no |
| password_require_numbers | Require numbers | `bool` | `true` | no |
| password_require_symbols | Require symbols | `bool` | `true` | no |
| password_require_uppercase | Require uppercase letters | `bool` | `true` | no |
| password_reuse_prevention | Number of previous passwords to prevent reuse | `number` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| account_alias | IAM account alias |
| arn | Not applicable for account baseline - returns null |
| config | Resolved configuration for this account baseline |
| ebs_encryption_enabled | Whether default EBS encryption is enabled |
| id | Account alias (if set) or name |
| imdsv2_enforced | Whether IMDSv2 is enforced for new instances |
| name | Account baseline name |
| s3_public_access_blocked | Whether S3 account-level public access is blocked |
<!-- END_TF_DOCS -->
