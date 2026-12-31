# Backup Cross-Region Module

Creates a cross-region backup copy configuration with an optional destination vault and copy actions.

## Features

- Automatic destination vault creation in target region
- Cross-region backup copy with lifecycle management
- Optional cold storage transition for destination copies
- Tag-based and resource-based selections
- Automatic IAM role creation
- Tier-based defaults

## Usage

### Basic (with tier)

```hcl
module "backup_cross_region" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-region?ref=main"

  destination_region = "us-west-2"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_vault_name = module.backup_vault.name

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
module "backup_cross_region" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-region?ref=main"

  destination_region = "us-west-2"

  name        = "myapp"
  environment = "production"

  source_vault_name       = module.backup_vault.name
  destination_kms_key_arn = module.kms_replica.arn

  # Custom schedule and lifecycle
  schedule                            = "cron(0 0/6 * * ? *)"
  source_delete_after_days            = 60
  destination_delete_after_days       = 180
  destination_cold_storage_after_days = 30

  selections = [
    {
      name      = "rds-instances"
      resources = ["arn:aws:rds:us-east-1:123456789012:db:*"]
    }
  ]

  tags = {
    Team = "platform"
  }
}
```

### With Existing Destination Vault

```hcl
module "backup_cross_region" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/backup-cross-region?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  source_vault_name        = module.backup_vault.name
  create_destination_vault = false
  destination_vault_arn    = "arn:aws:backup:us-west-2:123456789012:backup-vault:existing-vault"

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

Use the provider of the source region. `destination_region` places the destination vault, so no provider alias is needed.

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Enabled | No | No | Yes |
| Destination Delete After | 7 days | 30 days | 90 days |
| Destination Cold Storage After | n/a | n/a | n/a |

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
| create_destination_vault | Create a destination backup vault in the target region | `bool` | `true` | no |
| create_iam_role | Create an IAM role for AWS Backup operations | `bool` | `true` | no |
| destination_cold_storage_after_days | Number of days after creation to move destination copy to cold storage (overrides tier default) | `number` | `null` | no |
| destination_delete_after_days | Number of days after creation to delete the destination copy (overrides tier default) | `number` | `null` | no |
| destination_kms_key_arn | ARN of the KMS key for destination vault encryption | `string` | `null` | no |
| destination_region | Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source | `string` | `null` | no |
| destination_vault_arn | ARN of an existing destination vault (used if create_destination_vault is false) | `string` | `null` | no |
| destination_vault_name | Name for the destination vault (auto-generated if null) | `string` | `null` | no |
| iam_role_arn | ARN of an existing IAM role (used if create_iam_role is false) | `string` | `null` | no |
| schedule | Backup schedule in AWS cron or rate expression | `string` | `"cron(0 5 * * ? *)"` | no |
| selections | List of backup selections defining which resources to back up | <pre>list(object({<br/>    name      = string<br/>    resources = optional(list(string))<br/>    selection_tags = optional(list(object({<br/>      type  = string<br/>      key   = string<br/>      value = string<br/>    })))<br/>  }))</pre> | `[]` | no |
| source_delete_after_days | Number of days after creation to delete the source backup | `number` | `90` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Backup plan ARN |
| config | Resolved configuration for this cross-region backup |
| destination_vault_arn | ARN of the destination backup vault |
| iam_role_arn | ARN of the IAM role used for backup operations |
| id | Backup plan ID |
| name | Backup plan name |
<!-- END_TF_DOCS -->
