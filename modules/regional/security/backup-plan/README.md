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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/backup-plan?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/backup-plan?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/backup-plan?ref=main"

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
| vault_name | Name of the AWS Backup vault to store backups in | `string` | n/a | yes |
| cold_storage_after_days | Number of days after creation to move backup to cold storage (overrides tier default) | `number` | `null` | no |
| completion_window_minutes | Minutes after a backup job starts before it must complete | `number` | `180` | no |
| create_iam_role | Create an IAM role for AWS Backup selections | `bool` | `true` | no |
| delete_after_days | Number of days after creation to delete the backup (overrides tier default) | `number` | `null` | no |
| enable_continuous_backup | Enable continuous backup (point-in-time recovery) for supported resources (overrides tier default) | `bool` | `null` | no |
| iam_role_arn | ARN of an existing IAM role for backup selections (used if create_iam_role is false) | `string` | `null` | no |
| schedule | Backup schedule as an AWS cron expression in UTC (overrides tier default) | `string` | `null` | no |
| selections | List of backup selections defining which resources to back up | <pre>list(object({<br/>    name      = string<br/>    resources = optional(list(string))<br/>    selection_tags = optional(list(object({<br/>      type  = string<br/>      key   = string<br/>      value = string<br/>    })))<br/>  }))</pre> | `[]` | no |
| start_window_minutes | Minutes after scheduled time before a backup job is canceled | `number` | `60` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Backup plan ARN |
| config | Resolved configuration for this backup plan |
| iam_role_arn | ARN of the IAM role used for backup operations |
| id | Backup plan ID |
| name | Backup plan name |
| selection_ids | Map of backup selection names to their IDs |
<!-- END_TF_DOCS -->
