# Backup Cross-Region Module

Creates a cross-region backup copy configuration with an optional destination vault and copy actions.

## Features

- Automatic destination vault creation in target region
- Cross-region backup copy with lifecycle management
- Cold storage transition for destination copies (Enterprise)
- Tag-based and resource-based selections
- Automatic IAM role creation
- Tier-based defaults

## Usage

### Basic (with tier)

```hcl
module "backup_cross_region" {
  source = "../../modules/cross-region/backup-cross-region"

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
  source = "../../modules/cross-region/backup-cross-region"

  destination_region = "us-west-2"

  name        = "myapp"
  environment = "production"

  source_vault_name       = module.backup_vault.name
  destination_kms_key_arn = module.kms_replica.arn

  # Custom schedule and lifecycle
  schedule                            = "rate(6 hours)"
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
  source = "../../modules/cross-region/backup-cross-region"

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
| Destination Cold Storage After | n/a | n/a | 30 days |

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
| tier | Preset tier | `string` | `null` | no |
| create_destination_vault | Create destination vault | `bool` | `true` | no |
| destination_vault_arn | Existing destination vault ARN | `string` | `null` | no |
| destination_vault_name | Destination vault name | `string` | auto | no |
| destination_kms_key_arn | KMS key for destination vault | `string` | `null` | no |
| destination_region | Region of the destination vault | `string` | `null` (provider region) | no |
| schedule | Backup schedule expression | `string` | `"cron(0 5 * * ? *)"` | no |
| source_delete_after_days | Source backup retention | `number` | `90` | no |
| destination_delete_after_days | Destination copy retention | `number` | tier default | no |
| destination_cold_storage_after_days | Cold storage transition | `number` | tier default | no |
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
