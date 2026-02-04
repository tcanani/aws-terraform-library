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
  source = "path/to/modules/global/account/account-baseline"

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
