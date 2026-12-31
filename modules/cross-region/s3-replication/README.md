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
