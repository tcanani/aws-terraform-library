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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/backup-stack?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/backup-stack?ref=main"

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
| create_iam_role | Create an IAM role for AWS Backup operations | `bool` | `true` | no |
| delete_after_days | Number of days after creation to delete the backup (overrides tier default) | `number` | `null` | no |
| destination_region | Region of the vault that receives the copies. Required with enable_cross_region, unless destination_vault_arn is given | `string` | `null` | no |
| destination_vault_arn | ARN of an existing destination vault (creates new if null) | `string` | `null` | no |
| enable_cross_region | Enable cross-region backup copy | `bool` | `false` | no |
| kms_key_arn | KMS key ARN for vault encryption (uses AWS managed key if null) | `string` | `null` | no |
| schedule | Backup schedule in AWS cron or rate expression (overrides tier default) | `string` | `null` | no |
| selections | List of backup selections defining which resources to back up | <pre>list(object({<br/>    name      = string<br/>    resources = optional(list(string), [])<br/>    selection_tags = optional(list(object({<br/>      type  = string<br/>      key   = string<br/>      value = string<br/>    })), [])<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| vault_lock_enabled | Enable vault lock for immutable backups | `bool` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| config | Resolved configuration for this backup stack |
| cross_region_destination_vault_arn | Cross-region destination vault ARN |
| cross_region_plan_id | Cross-region backup plan ID |
| plan_arn | Backup plan ARN |
| plan_iam_role_arn | IAM role ARN used for backup operations |
| plan_id | Backup plan ID |
| vault_arn | Backup vault ARN |
| vault_id | Backup vault ID |
| vault_name | Backup vault name |
<!-- END_TF_DOCS -->
