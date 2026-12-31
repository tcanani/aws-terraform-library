# Backup Vault Module

Creates an AWS Backup vault with optional vault lock, access policy, and SNS notifications.

## Features

- Customer-managed KMS encryption (Standard/Enterprise)
- Vault lock for immutable backups (Enterprise)
- Configurable retention periods
- Access policy support
- SNS notifications for backup events
- Tier-based defaults

## Usage

### Basic (with tier)

```hcl
module "backup_vault" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/backup-vault?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  kms_key_arn = module.kms.arn
}
```

### Enterprise with Vault Lock

```hcl
module "backup_vault" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/backup-vault?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  kms_key_arn = module.kms.arn

  # Vault lock is enabled by default for enterprise tier
  # Governance mode: administrators can still remove the lock.
  # Set changeable_for_days to make it permanent
}
```

### Advanced (custom configuration)

```hcl
module "backup_vault" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/backup-vault?ref=main"

  name        = "myapp"
  environment = "production"

  # Custom KMS encryption
  use_custom_kms = true
  kms_key_arn    = module.kms.arn

  # Custom vault lock
  enable_vault_lock   = true
  min_retention_days  = 30
  max_retention_days  = 365
  changeable_for_days = 7

  # Notifications
  notification_sns_topic_arn = module.sns.topic_arn
  notification_events = [
    "BACKUP_JOB_FAILED",
    "RESTORE_JOB_FAILED",
    "COPY_JOB_FAILED",
  ]

  # Access policy
  access_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::123456789012:root" }
        Action    = "backup:CopyIntoBackupVault"
        Resource  = "*"
      }
    ]
  })

  tags = {
    Team = "platform"
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Custom KMS | No | Yes | Yes |
| Vault Lock | No | No | Yes |
| Min Retention (days) | 1 | 1 | 7 |
| Max Retention (days) | 30 | 365 | 1825 |
| Changeable For (days) | n/a | n/a | 3 |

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
| access_policy | JSON string of the vault access policy | `string` | `null` | no |
| changeable_for_days | Turns on compliance mode: after this number of days (3 or more) nobody, not even AWS, can remove the lock. When null, the lock is in governance mode and an administrator can remove it | `number` | `null` | no |
| enable_vault_lock | Enable vault lock for immutable backups (overrides tier default) | `bool` | `null` | no |
| kms_key_arn | ARN of the KMS key for vault encryption (uses AWS managed key if null) | `string` | `null` | no |
| max_retention_days | Maximum retention period in days for vault lock (overrides tier default) | `number` | `null` | no |
| min_retention_days | Minimum retention period in days for vault lock (overrides tier default) | `number` | `null` | no |
| notification_events | List of backup vault events to notify on | `list(string)` | <pre>[<br/>  "BACKUP_JOB_FAILED",<br/>  "RESTORE_JOB_FAILED"<br/>]</pre> | no |
| notification_sns_topic_arn | ARN of the SNS topic for vault event notifications | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| use_custom_kms | Whether to use a custom KMS key (overrides tier default) | `bool` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Backup vault ARN |
| config | Resolved configuration for this backup vault |
| id | Backup vault ID |
| name | Backup vault name |
| recovery_points | Number of recovery points in the vault |
<!-- END_TF_DOCS -->
