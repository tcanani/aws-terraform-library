# Enterprise Platform - Shared Services Account

Step 2 of 3. Creates the network hub and the central backup vault. See the [overview](../).

## What's Included

- VPC with NAT gateways
- Transit Gateway, shared with the application account
- Backup vault that receives copies from the application account
- KMS keys
- Security group for a bastion
- Account baseline

## Prerequisites

- Terraform >= 1.14.0
- [master-account](../master-account/) deployed
- Credentials of the shared services account

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Inputs

| Name | Description | Required |
|------|-------------|:--------:|
| `app_account_id` | ID of the application account | yes |
| `aws_region` | AWS region (default `us-east-1`) | no |
| `name` | Project name (default `enterprise`) | no |
| `environment` | Environment (default `production`) | no |

## Next Step

Pass these outputs to [app-account](../app-account/):

| Output | Variable |
|--------|----------|
| `transit_gateway_id` | `transit_gateway_id` |
| `backup_vault_arn` | `backup_destination_vault_arn` |
| `kms_backup_key_arn` | `shared_backup_kms_key_arn` |
