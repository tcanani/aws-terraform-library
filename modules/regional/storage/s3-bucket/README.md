# S3 Bucket Module

Terraform module for creating Amazon S3 buckets with tier-based configuration, supporting versioning, encryption, lifecycle rules, replication, and object lock.

## Features

- **Tier-based Configuration**: Preset configurations for starter, standard, and enterprise tiers
- **Encryption**: Server-side encryption with AES-256 or KMS
- **Versioning**: Optional versioning with MFA delete support
- **Lifecycle Rules**: Flexible object lifecycle management
- **Intelligent-Tiering**: Automatic storage class optimization
- **Access Logging**: S3 access logging support
- **Cross-Region Replication**: Replicate objects to another bucket
- **Object Lock**: WORM compliance with Governance or Compliance modes

## Usage

### Basic (Starter Tier)

```hcl
module "bucket" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/s3-bucket?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  bucket_suffix = "uploads"
}
```

### Standard Tier (Versioning + Logging)

```hcl
module "bucket" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/s3-bucket?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"

  bucket_suffix = "data"

  # Access logging (requires log bucket to exist)
  access_log_bucket = module.log_bucket.name
  access_log_prefix = "s3-access-logs/"
}
```

### Enterprise Tier (Full Features)

```hcl
module "bucket" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/s3-bucket?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  bucket_suffix = "documents"

  # KMS encryption
  encryption_type = "aws:kms"
  kms_key_id      = module.kms.key_arn

  # Access logging
  access_log_bucket = module.log_bucket.name

  # Cross-region replication
  replication_enabled            = true
  replication_destination_bucket = "arn:aws:s3:::myapp-production-documents-replica"
}
```

### Custom Configuration with Lifecycle Rules

```hcl
module "bucket" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/s3-bucket?ref=main"

  name        = "myapp"
  environment = "production"

  bucket_suffix      = "archives"
  versioning_enabled = true

  lifecycle_rules = [
    {
      id      = "archive-old-objects"
      enabled = true
      prefix  = "data/"
      transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        },
        {
          days          = 90
          storage_class = "GLACIER"
        }
      ]
      noncurrent_version_expiration_days = 90
      abort_incomplete_multipart_upload_days = 7
    }
  ]
}
```

### With CORS Configuration

```hcl
module "bucket" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/s3-bucket?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  bucket_suffix = "uploads"

  cors_rules = [
    {
      allowed_methods = ["GET", "PUT", "POST"]
      allowed_origins = ["https://myapp.example.com"]
      allowed_headers = ["*"]
      expose_headers  = ["ETag"]
      max_age_seconds = 3000
    }
  ]
}
```

### With Object Lock (Compliance)

```hcl
module "bucket" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/storage/s3-bucket?ref=main"

  name        = "myapp"
  environment = "production"

  bucket_suffix       = "legal-hold"
  object_lock_enabled = true
  object_lock_mode    = "COMPLIANCE"
  object_lock_days    = 365

  # Versioning is required for object lock
  versioning_enabled = true
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Versioning | No | Yes | Yes |
| Intelligent-Tiering | No | No | Yes |
| Access Logging | No | Yes | Yes |
| Replication | No | No | No* |
| Object Lock | No | No | No* |

*Replication and Object Lock must be explicitly enabled with required parameters.

## Notes

- **Bucket Naming**: Bucket name is `{name}-{environment}-{bucket_suffix}` (suffix is optional)
- **Object Lock**: Must be enabled at bucket creation and requires versioning
- **Replication**: Requires versioning and a destination bucket ARN
- **Logging**: Requires a separate log bucket to already exist
- **Force Destroy**: Be careful with this option in production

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
| access_log_bucket | Target bucket for access logs | `string` | `null` | no |
| access_log_prefix | Prefix for access log objects | `string` | `"logs/"` | no |
| access_logging_enabled | Enable access logging (overrides tier default) | `bool` | `null` | no |
| block_public_access | Block all public access to the bucket | `bool` | `true` | no |
| bucket_key_enabled | Enable S3 Bucket Key for KMS encryption (reduces KMS costs) | `bool` | `true` | no |
| bucket_suffix | Optional suffix for bucket name (bucket name will be: name-environment-suffix) | `string` | `null` | no |
| cors_rules | CORS rules for the bucket | <pre>list(object({<br/>    allowed_headers = optional(list(string), ["*"])<br/>    allowed_methods = list(string)<br/>    allowed_origins = list(string)<br/>    expose_headers  = optional(list(string), [])<br/>    max_age_seconds = optional(number, 3000)<br/>  }))</pre> | `[]` | no |
| encryption_type | Encryption type: AES256 or aws:kms | `string` | `"AES256"` | no |
| force_destroy | Allow bucket deletion even if not empty | `bool` | `false` | no |
| intelligent_tiering_archive_enabled | Also move objects not read for 90 days to the archive tiers of Intelligent-Tiering. They then need a restore, which takes hours, before they can be read | `bool` | `false` | no |
| intelligent_tiering_enabled | Enable Intelligent-Tiering configuration (overrides tier default) | `bool` | `null` | no |
| kms_key_id | KMS key ID for encryption (required if encryption_type is aws:kms) | `string` | `null` | no |
| lifecycle_rules | Lifecycle rules for the bucket | <pre>list(object({<br/>    id      = string<br/>    enabled = optional(bool, true)<br/>    prefix  = optional(string, "")<br/>    tags    = optional(map(string), {})<br/><br/>    # Transitions<br/>    transitions = optional(list(object({<br/>      days          = number<br/>      storage_class = string # STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, DEEP_ARCHIVE<br/>    })), [])<br/><br/>    # Noncurrent version transitions<br/>    noncurrent_version_transitions = optional(list(object({<br/>      noncurrent_days = number<br/>      storage_class   = string<br/>    })), [])<br/><br/>    # Expiration<br/>    expiration_days                        = optional(number)<br/>    noncurrent_version_expiration_days     = optional(number)<br/>    expired_object_delete_marker           = optional(bool, false)<br/>    abort_incomplete_multipart_upload_days = optional(number)<br/>  }))</pre> | `[]` | no |
| mfa_delete | Require MFA for object deletion | `bool` | `false` | no |
| object_lock_days | Object Lock default retention days | `number` | `30` | no |
| object_lock_enabled | Enable Object Lock (overrides tier default) | `bool` | `null` | no |
| object_lock_mode | Object Lock default retention mode (GOVERNANCE or COMPLIANCE) | `string` | `"GOVERNANCE"` | no |
| policy | Bucket policy JSON document | `string` | `null` | no |
| replication_destination_bucket | Destination bucket ARN for replication | `string` | `null` | no |
| replication_enabled | Enable cross-region replication (overrides tier default) | `bool` | `null` | no |
| replication_role_arn | IAM role ARN for replication (if not provided, a role is created) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| versioning_enabled | Enable versioning (overrides tier default) | `bool` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Bucket ARN |
| bucket | Bucket name |
| bucket_domain_name | Bucket domain name |
| bucket_regional_domain_name | Bucket regional domain name |
| config | Resolved configuration for this bucket |
| hosted_zone_id | Route 53 hosted zone ID for the bucket |
| id | Bucket name |
| name | Bucket name (alias for id) |
| region | AWS region |
| replication_role_arn | IAM role ARN used for replication (if created) |
| website_domain | Website domain (if configured) |
| website_endpoint | Website endpoint (if configured) |
<!-- END_TF_DOCS -->
