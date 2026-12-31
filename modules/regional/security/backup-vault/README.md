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
  source = "../../modules/regional/security/backup-vault"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  kms_key_arn = module.kms.arn
}
```

### Enterprise with Vault Lock

```hcl
module "backup_vault" {
  source = "../../modules/regional/security/backup-vault"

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
  source = "../../modules/regional/security/backup-vault"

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
| tier | Preset tier | `string` | `null` | no |
| kms_key_arn | KMS key ARN for encryption | `string` | `null` | no |
| use_custom_kms | Use custom KMS key | `bool` | tier default | no |
| enable_vault_lock | Enable vault lock | `bool` | tier default | no |
| min_retention_days | Min retention for vault lock | `number` | tier default | no |
| max_retention_days | Max retention for vault lock | `number` | tier default | no |
| changeable_for_days | Days before the lock becomes permanent (compliance mode) | `number` | `null` (governance mode) | no |
| access_policy | Vault access policy JSON | `string` | `null` | no |
| notification_sns_topic_arn | SNS topic ARN for notifications | `string` | `null` | no |
| notification_events | Events to notify on | `list(string)` | `["BACKUP_JOB_FAILED", "RESTORE_JOB_FAILED"]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Backup vault ID |
| arn | Backup vault ARN |
| name | Backup vault name |
| recovery_points | Number of recovery points |
| config | Resolved configuration |
