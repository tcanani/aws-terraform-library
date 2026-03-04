# Backup Stack

Deploys an AWS Backup composition with a vault, backup plan, and tag-based resource selections. Resources tagged with `Backup=true` or `Component=database` are backed up on a daily schedule.

## What's Included

- AWS Backup vault with optional vault lock for immutable backups
- Backup plan with configurable schedule and retention
- Tag-based resource selections (multiple selection groups)
- IAM role for backup operations
- Optional cross-region backup replication

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- HCP Terraform account with access to the `canani` organization (or update sources to use GitHub)
- Existing AWS resources tagged with `Backup=true` to be backed up

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Tier

Standard (configurable via `tier` variable)

## Estimated Cost

~$5-50/month (varies by number of resources, backup frequency, and retention period)
