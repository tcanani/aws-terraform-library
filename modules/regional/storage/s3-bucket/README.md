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
  source = "path/to/modules/regional/storage/s3-bucket"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  bucket_suffix = "uploads"
}
```

### Standard Tier (Versioning + Logging)

```hcl
module "bucket" {
  source = "path/to/modules/regional/storage/s3-bucket"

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
  source = "path/to/modules/regional/storage/s3-bucket"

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
  source = "path/to/modules/regional/storage/s3-bucket"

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
  source = "path/to/modules/regional/storage/s3-bucket"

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
  source = "path/to/modules/regional/storage/s3-bucket"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| tier | Preset tier (starter/standard/enterprise) | `string` | `null` | no |
| bucket_suffix | Optional suffix for bucket name | `string` | `null` | no |
| force_destroy | Allow bucket deletion even if not empty | `bool` | `false` | no |
| versioning_enabled | Enable versioning | `bool` | `null` | no |
| mfa_delete | Require MFA for object deletion | `bool` | `false` | no |
| encryption_type | Encryption type (AES256 or aws:kms) | `string` | `"AES256"` | no |
| kms_key_id | KMS key ID for encryption | `string` | `null` | no |
| bucket_key_enabled | Enable S3 Bucket Key for KMS | `bool` | `true` | no |
| block_public_access | Block all public access | `bool` | `true` | no |
| acl | Canned ACL | `string` | `"private"` | no |
| policy | Bucket policy JSON | `string` | `null` | no |
| cors_rules | CORS rules | `list(object)` | `[]` | no |
| lifecycle_rules | Lifecycle rules | `list(object)` | `[]` | no |
| intelligent_tiering_enabled | Enable Intelligent-Tiering | `bool` | `null` | no |
| intelligent_tiering_archive_enabled | Also archive objects not read for 90 days; reading them needs a restore | `bool` | `false` | no |
| access_logging_enabled | Enable access logging | `bool` | `null` | no |
| access_log_bucket | Target bucket for access logs | `string` | `null` | no |
| access_log_prefix | Prefix for access log objects | `string` | `"logs/"` | no |
| replication_enabled | Enable cross-region replication | `bool` | `null` | no |
| replication_destination_bucket | Destination bucket ARN for replication | `string` | `null` | no |
| replication_role_arn | IAM role ARN for replication | `string` | `null` | no |
| object_lock_enabled | Enable Object Lock | `bool` | `null` | no |
| object_lock_mode | Object Lock default retention mode | `string` | `"GOVERNANCE"` | no |
| object_lock_days | Object Lock default retention days | `number` | `30` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Bucket name |
| arn | Bucket ARN |
| name | Bucket name |
| bucket | Bucket name |
| bucket_domain_name | Bucket domain name |
| bucket_regional_domain_name | Bucket regional domain name |
| region | AWS region |
| hosted_zone_id | Route 53 hosted zone ID |
| website_endpoint | Website endpoint (if configured) |
| website_domain | Website domain (if configured) |
| replication_role_arn | IAM role ARN for replication |
| config | Resolved configuration summary |

## Notes

- **Bucket Naming**: Bucket name is `{name}-{environment}-{bucket_suffix}` (suffix is optional)
- **Object Lock**: Must be enabled at bucket creation and requires versioning
- **Replication**: Requires versioning and a destination bucket ARN
- **Logging**: Requires a separate log bucket to already exist
- **Force Destroy**: Be careful with this option in production
