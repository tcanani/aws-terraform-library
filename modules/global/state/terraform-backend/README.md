# Terraform Backend (Bootstrap)

Creates the S3 bucket and DynamoDB table required for Terraform remote state management.

## Important

This module should be applied **before** any other infrastructure. Its own state is stored locally (chicken-and-egg problem). Run `terraform apply` once to create the backend resources, then configure `backend "s3"` in your other projects.

## Usage

```hcl
module "terraform_backend" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/state/terraform-backend?ref=v1.0.0"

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
#     dynamodb_table = "mycompany-production-terraform-locks"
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
