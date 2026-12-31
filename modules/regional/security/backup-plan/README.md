# Backup Plan Module

Creates an AWS Backup plan with configurable schedule, lifecycle, and resource selections.

## Features

- Configurable backup schedule (cron or rate expressions)
- Lifecycle management with cold storage and deletion
- Continuous backup / point-in-time recovery (Enterprise)
- Tag-based and resource-based selections
- Automatic IAM role creation
- Tier-based defaults

## Usage

### Basic (with tier)

```hcl
module "backup_plan" {
  source = "../../modules/regional/security/backup-plan"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vault_name = module.backup_vault.name

  selections = [
    {
      name      = "all-tagged-resources"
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
module "backup_plan" {
  source = "../../modules/regional/security/backup-plan"

  name        = "myapp"
  environment = "production"

  vault_name = module.backup_vault.name

  # Custom schedule - every 6 hours
  # Recovery points stay in cold storage for at least 90 days: 14 + 90 = 104
  schedule          = "cron(0 0/6 * * ? *)"
  delete_after_days = 104
  cold_storage_after_days = 14
  enable_continuous_backup = true

  start_window_minutes     = 120
  completion_window_minutes = 360

  # Multiple selections
  selections = [
    {
      name      = "rds-instances"
      resources = ["arn:aws:rds:us-east-1:123456789012:db:mydb"]
    },
    {
      name      = "tagged-resources"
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

### With Existing IAM Role

```hcl
module "backup_plan" {
  source = "../../modules/regional/security/backup-plan"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vault_name      = module.backup_vault.name
  create_iam_role = false
  iam_role_arn    = "arn:aws:iam::123456789012:role/existing-backup-role"

  selections = [
    {
      name      = "all-rds"
      resources = ["arn:aws:rds:*:*:db:*"]
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Schedule | Daily at 5 AM | Daily at 5 AM | Every 4 hours |
| Delete After | 7 days | 30 days | 90 days (point-in-time recovery: 35 days) |
| Cold Storage After | n/a | n/a | n/a |
| Continuous Backup | No | No | Yes |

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
| vault_name | Backup vault name | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| schedule | Backup schedule expression | `string` | tier default | no |
| delete_after_days | Days until deletion | `number` | tier default | no |
| cold_storage_after_days | Days until cold storage | `number` | tier default | no |
| enable_continuous_backup | Enable PITR | `bool` | tier default | no |
| start_window_minutes | Start window | `number` | `60` | no |
| completion_window_minutes | Completion window | `number` | `180` | no |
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
| selection_ids | Map of selection names to IDs |
| iam_role_arn | IAM role ARN used for backups |
| config | Resolved configuration |
