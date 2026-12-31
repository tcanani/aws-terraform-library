# Terraform Backend (Bootstrap)

Creates the S3 bucket and DynamoDB table required for Terraform remote state management.

## Important

This module should be applied **before** any other infrastructure. Its own state is stored locally (chicken-and-egg problem). Run `terraform apply` once to create the backend resources, then configure `backend "s3"` in your other projects.

## Usage

```hcl
module "terraform_backend" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/state/terraform-backend?ref=main"

  name        = "mycompany"
  environment = "production"
  tier        = "standard"
}

# After apply, use the outputs to configure backend in other projects:
#
# terraform {
#   backend "s3" {
#     bucket         = "mycompany-production-terraform-state-123456789012"
#     key            = "production/terraform.tfstate"
#     use_lockfile   = true # locks in S3; replaces the deprecated dynamodb_table
#     region         = "us-east-1"
#     encrypt        = true
#   }
# }
```

## Tier Differences

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Encryption | SSE-S3 (free) | SSE-KMS (AWS managed) | SSE-KMS (dedicated CMK) |
| Access Logging | No | No | Yes |
| Noncurrent Version Retention | None | 90 days | 365 days |
| DynamoDB PITR | No | No | Yes |
| Deletion Protection | No | Yes | Yes |
| TLS Enforcement | Yes | Yes | Yes |
| Versioning | Yes | Yes | Yes |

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
| bucket_name | Custom S3 bucket name. If null, auto-generated as {name}-{environment}-terraform-state-{account_id} | `string` | `null` | no |
| dynamodb_table_name | Custom DynamoDB table name. If null, auto-generated as {name}-{environment}-terraform-locks | `string` | `null` | no |
| enable_access_logging | Enable S3 access logging to a separate bucket | `bool` | `null` | no |
| enable_deletion_protection | Enable deletion protection on DynamoDB table | `bool` | `null` | no |
| enable_dynamodb_pitr | Enable DynamoDB point-in-time recovery | `bool` | `null` | no |
| encryption_type | S3 encryption: SSE-S3 (free), SSE-KMS-MANAGED (AWS managed key), SSE-KMS-CMK (dedicated key) | `string` | `null` | no |
| force_destroy | Allow S3 bucket destruction even with state files inside (use with caution) | `bool` | `false` | no |
| noncurrent_version_expiration_days | Days to retain noncurrent state file versions (0 to disable lifecycle rule) | `number` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | S3 bucket ARN |
| backend_config | Backend configuration values for use in other Terraform projects |
| config | Resolved configuration for Terraform backend |
| id | S3 bucket name (primary identifier) |
| name | S3 bucket name |
<!-- END_TF_DOCS -->
