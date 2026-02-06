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
  source = "../../modules/cross-region/backup-cross-account"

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
  source = "../../modules/cross-region/backup-cross-account"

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
  source = "../../modules/cross-region/backup-cross-account"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| source_vault_name | Source vault name | `string` | n/a | yes |
| source_account_id | Source AWS account ID | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| create_destination_vault | Create destination vault | `bool` | `true` | no |
| destination_vault_arn | Existing destination vault ARN | `string` | `null` | no |
| destination_vault_name | Destination vault name | `string` | auto | no |
| destination_kms_key_arn | KMS key for destination vault | `string` | `null` | no |
| destination_account_ids | Allowed account IDs | `list(string)` | `[]` | no |
| schedule | Backup schedule expression | `string` | `"cron(0 5 * * ? *)"` | no |
| destination_delete_after_days | Destination copy retention | `number` | tier default | no |
| selections | Resource selections | `list(object)` | `[]` | no |
| create_iam_role | Create IAM role | `bool` | `true` | no |
| iam_role_arn | Existing IAM role ARN | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Backup plan ID |
| arn | Backup plan ARN |
| name | Backup plan name |
| destination_vault_arn | Destination vault ARN |
| iam_role_arn | IAM role ARN |
| config | Resolved configuration |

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
