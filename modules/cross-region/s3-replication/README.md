# S3 Cross-Region Replication Module

Configures S3 Cross-Region Replication (CRR) with automatic destination bucket creation and IAM role setup.

## Features

- Destination bucket creation with encryption and public access block
- IAM role with least-privilege replication permissions
- KMS encryption support for both source and destination
- Prefix-based filtering
- Delete marker replication
- Configurable destination storage class

## Usage

```hcl
module "s3_replication" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/cross-region/s3-replication?ref=main"

  destination_region = "us-west-2"

  name        = "myapp"
  environment = "production"

  source_bucket_arn = module.primary_bucket.arn
  source_bucket_id  = module.primary_bucket.id
  source_kms_key_id = module.primary_kms.key_arn

  destination_kms_key_id    = module.secondary_kms.key_arn
  destination_storage_class = "STANDARD_IA"
}
```

## Notes

- Source bucket must have versioning enabled
- Both source and destination buckets must have versioning enabled
- Use the provider of the source region. `destination_region` places the destination resources, so no provider alias is needed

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
| source_bucket_arn | ARN of the source S3 bucket | `string` | n/a | yes |
| source_bucket_id | ID/name of the source S3 bucket | `string` | n/a | yes |
| create_destination_bucket | Create a destination bucket (false to use existing) | `bool` | `true` | no |
| destination_bucket_arn | ARN of an existing destination bucket (when create_destination_bucket is false) | `string` | `null` | no |
| destination_bucket_name | Name for the destination bucket (auto-generated if null) | `string` | `null` | no |
| destination_kms_key_id | KMS key ARN for encrypting the destination bucket | `string` | `null` | no |
| destination_region | Region of the resources on the destination side. When null, they are created in the region of the provider, which is the same region as the source | `string` | `null` | no |
| destination_storage_class | Storage class for replicated objects | `string` | `"STANDARD"` | no |
| prefix_filter | S3 key prefix to filter replication (empty = all objects) | `string` | `""` | no |
| replicate_delete_markers | Replicate delete markers to destination | `bool` | `true` | no |
| source_kms_key_id | KMS key ARN used to encrypt source objects (required if source uses KMS) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Destination bucket ARN |
| config | Resolved configuration for this replication |
| destination_bucket_arn | Destination bucket ARN |
| destination_bucket_name | Destination bucket name |
| id | Replication configuration ID |
| name | Destination bucket name |
| replication_role_arn | IAM role ARN used for replication |
<!-- END_TF_DOCS -->
