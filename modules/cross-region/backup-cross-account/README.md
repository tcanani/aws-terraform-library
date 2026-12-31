# Backup Cross-Account Module

Creates a cross-account backup copy configuration with vault policies for cross-account access and copy actions.

## Features

- Backup plan in the account that has the resources
- Vault in another account, with the policy that lets the copies in
- IAM role for AWS Backup
- Retention set by tier

## Usage

The module works in two accounts at once, so it takes two provider configurations.

```hcl
provider "aws" {
  region = "us-east-1" # the account with the resources
}

provider "aws" {
  alias  = "backup"
  region = "us-east-1"

  assume_role {
    role_arn = "arn:aws:iam::222222222222:role/terraform"
  }
}

module "backup_cross_account" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-account?ref=main"

  providers = {
    aws             = aws
    aws.destination = aws.backup
  }

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_vault_name       = module.backup_vault.name
  destination_kms_key_arn = aws_kms_key.backup.arn # a key of the destination account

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

### Vault that already exists

Nothing is created in the destination account, so the default provider can fill both places. The policy of the vault must allow the copies.

```hcl
module "backup_cross_account" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-account?ref=main"

  providers = {
    aws             = aws
    aws.destination = aws
  }

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_vault_name        = module.backup_vault.name
  create_destination_vault = false
  destination_vault_arn    = "arn:aws:backup:us-east-1:222222222222:backup-vault:central-vault"

  selections = [
    {
      name      = "databases"
      resources = ["arn:aws:rds:*:*:db:*"]
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Destination Delete After | 7 days | 30 days | 90 days |

## Before the First Copy

- Both accounts must be in the same AWS Organization, with cross-account backup turned on in the AWS Backup settings of the management account.
- To copy resources encrypted with your own KMS key, share that key with the destination account.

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
| source_vault_name | Name of the source backup vault | `string` | n/a | yes |
| additional_source_account_ids | Other AWS account IDs allowed to copy backups to the destination vault | `list(string)` | `[]` | no |
| create_destination_vault | Create a destination backup vault in the target account | `bool` | `true` | no |
| create_iam_role | Create an IAM role for AWS Backup cross-account operations | `bool` | `true` | no |
| destination_delete_after_days | Number of days after creation to delete the destination copy (overrides tier default) | `number` | `null` | no |
| destination_kms_key_arn | ARN of the KMS key for destination vault encryption | `string` | `null` | no |
| destination_vault_arn | ARN of an existing destination vault (used if create_destination_vault is false) | `string` | `null` | no |
| destination_vault_name | Name for the destination vault (auto-generated if null) | `string` | `null` | no |
| iam_role_arn | ARN of an existing IAM role (used if create_iam_role is false) | `string` | `null` | no |
| schedule | Backup schedule in AWS cron or rate expression | `string` | `"cron(0 5 * * ? *)"` | no |
| selections | List of backup selections defining which resources to back up | <pre>list(object({<br/>    name      = string<br/>    resources = optional(list(string))<br/>    selection_tags = optional(list(object({<br/>      type  = string<br/>      key   = string<br/>      value = string<br/>    })))<br/>  }))</pre> | `[]` | no |
| source_delete_after_days | Number of days after creation to delete the backup in the source vault | `number` | `7` | no |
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
