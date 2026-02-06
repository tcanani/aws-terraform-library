# Backup Stack Composition

Terraform composition that combines Backup Vault, Backup Plan, and optional Cross-Region Backup into a one-stop backup configuration.

## What's Included

- **Backup Vault** with optional KMS encryption and vault lock
- **Backup Plan** with configurable schedule, retention, and resource selections
- **Cross-Region Backup** for disaster recovery (optional, enterprise recommended)

## Usage

### Basic Backup

```hcl
module "backup" {
  source = "path/to/compositions/backup-stack"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  selections = [
    {
      name = "tagged-resources"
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

### Enterprise with Cross-Region

```hcl
module "backup" {
  source = "path/to/compositions/backup-stack"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  kms_key_arn        = aws_kms_key.backup.arn
  vault_lock_enabled = true

  selections = [
    {
      name      = "databases"
      resources = ["arn:aws:rds:*:*:cluster:*"]
    }
  ]

  enable_cross_region  = true
  destination_region   = "us-west-2"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
