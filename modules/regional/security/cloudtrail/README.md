# CloudTrail Module

Configures AWS CloudTrail with S3 storage, CloudWatch Logs integration, and data event logging.

## Features

- CloudTrail with automatic S3 bucket creation
- S3 bucket with encryption, versioning, lifecycle, and security policies
- CloudWatch Logs integration with IAM role
- Multi-region trail support
- Organization trail support
- S3 and Lambda data event logging
- CloudTrail Insights (API call/error rate)
- Log file integrity validation

## Usage

### Basic

```hcl
module "cloudtrail" {
  source = "path/to/modules/regional/security/cloudtrail"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with KMS and Organization Trail

```hcl
module "cloudtrail" {
  source = "path/to/modules/regional/security/cloudtrail"

  name        = "mycompany"
  environment = "production"
  tier        = "enterprise"

  is_organization_trail = true
  s3_kms_key_id         = module.kms.key_arn
  sns_topic_arn         = module.alerts.topic_arn
}
```

### External S3 Bucket

```hcl
module "cloudtrail" {
  source = "path/to/modules/regional/security/cloudtrail"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  create_s3_bucket = false
  s3_bucket_name   = "my-existing-cloudtrail-bucket"
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Multi-Region | No | Yes | Yes |
| CloudWatch Logs | No | Yes | Yes |
| CW Log Retention | 7 days | 30 days | 90 days |
| S3 Log Retention | 90 days | 365 days | 730 days |
| S3 Data Events | No | No | Yes |
| Lambda Data Events | No | No | Yes |
| Insights | No | Yes | Yes |
