# Backup Cross-Account Module

Creates a cross-account backup copy configuration with vault policies for cross-account access and copy actions.

## Features

- Automatic destination vault creation in target account
- Cross-account vault access policy
- Backup copy with lifecycle management
- Multi-account support with configurable access
- Automatic IAM role with cross-account permissions
- Tier-based defaults

## Usage

### Basic (with tier)

```hcl
module "backup_cross_account" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-account?ref=main"

  providers = {
    aws = aws.backup_account
  }

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_vault_name  = module.backup_vault.name
  source_account_id  = "111111111111"

  destination_account_ids = ["222222222222"]

  selections = [
    {
      name = "all-tagged"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Backup"
          value = "true"
        }
      ]
    }
  ]
}
```

### Advanced (custom configuration)

```hcl
module "backup_cross_account" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-account?ref=main"

  providers = {
    aws = aws.central_backup
  }

  name        = "myapp"
  environment = "production"

  source_vault_name  = "myapp-production-backup-vault"
  source_account_id  = "111111111111"

  # Destination vault configuration
  destination_vault_name  = "central-backup-vault"
  destination_kms_key_arn = module.kms.arn

  # Allow multiple accounts to copy to this vault
  destination_account_ids = [
    "222222222222",
    "333333333333",
  ]

  # Custom schedule and retention
  schedule                      = "rate(6 hours)"
  destination_delete_after_days = 180

  selections = [
    {
      name      = "rds-instances"
      resources = ["arn:aws:rds:*:*:db:*"]
    },
    {
      name = "tagged-resources"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Environment"
          value = "production"
        }
      ]
    }
  ]

  tags = {
    Team = "platform"
  }
}
```

### With Existing Destination Vault

```hcl
module "backup_cross_account" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-account?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_vault_name  = module.backup_vault.name
  source_account_id  = "111111111111"

  create_destination_vault = false
  destination_vault_arn    = "arn:aws:backup:us-east-1:999999999999:backup-vault:central-vault"

  selections = [
    {
      name = "all-tagged"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Backup"
          value = "true"
        }
      ]
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Enabled | No | No | Yes |
| Destination Delete After | 7 days | 30 days | 90 days |

## Notes

### Cross-Account Setup

For cross-account backup to work, you need:

1. **Source account:** A backup vault with backups
2. **Destination account:** This module creates the destination vault with appropriate access policies
3. **AWS Organizations:** Cross-account backup requires AWS Organizations and opt-in for cross-account backup in the AWS Backup settings

### Vault Access Policy

The module automatically creates a vault access policy that allows:
- The source account to copy backups into the destination vault
- Any additional accounts specified in `destination_account_ids` to copy backups
- Describe access for the source and destination accounts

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
| source_account_id | AWS account ID that owns the source backup vault | `string` | n/a | yes |
| source_vault_name | Name of the source backup vault | `string` | n/a | yes |
| create_destination_vault | Create a destination backup vault in the target account | `bool` | `true` | no |
| create_iam_role | Create an IAM role for AWS Backup cross-account operations | `bool` | `true` | no |
| destination_account_ids | List of AWS account IDs allowed to copy backups to this vault | `list(string)` | `[]` | no |
| destination_delete_after_days | Number of days after creation to delete the destination copy (overrides tier default) | `number` | `null` | no |
| destination_kms_key_arn | ARN of the KMS key for destination vault encryption | `string` | `null` | no |
| destination_vault_arn | ARN of an existing destination vault (used if create_destination_vault is false) | `string` | `null` | no |
| destination_vault_name | Name for the destination vault (auto-generated if null) | `string` | `null` | no |
| iam_role_arn | ARN of an existing IAM role (used if create_iam_role is false) | `string` | `null` | no |
| schedule | Backup schedule in AWS cron or rate expression | `string` | `"cron(0 5 * * ? *)"` | no |
| selections | List of backup selections defining which resources to back up | <pre>list(object({<br/>    name      = string<br/>    resources = optional(list(string))<br/>    selection_tags = optional(list(object({<br/>      type  = string<br/>      key   = string<br/>      value = string<br/>    })))<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Backup plan ARN |
| config | Resolved configuration for this cross-account backup |
| destination_vault_arn | ARN of the destination backup vault |
| iam_role_arn | ARN of the IAM role used for cross-account backup operations |
| id | Backup plan ID |
| name | Backup plan name |
<!-- END_TF_DOCS -->
