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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/cloudtrail?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with KMS and Organization Trail

```hcl
module "cloudtrail" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/cloudtrail?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/cloudtrail?ref=main"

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
| cloudwatch_log_group_name | CloudWatch log group name (auto-generated if null) | `string` | `null` | no |
| cloudwatch_log_retention_days | CloudWatch log retention in days | `number` | `null` | no |
| create_s3_bucket | Create a new S3 bucket for CloudTrail logs | `bool` | `true` | no |
| enable_cloudwatch_logs | Send CloudTrail events to CloudWatch Logs | `bool` | `null` | no |
| enable_insight_selectors | Enable CloudTrail Insights | `bool` | `null` | no |
| enable_lambda_data_events | Enable Lambda invocation event logging | `bool` | `null` | no |
| enable_log_file_validation | Enable log file integrity validation | `bool` | `true` | no |
| enable_s3_data_events | Enable S3 data event logging | `bool` | `null` | no |
| include_global_service_events | Include global service events (IAM, STS) | `bool` | `true` | no |
| is_multi_region | Enable multi-region trail | `bool` | `null` | no |
| is_organization_trail | Enable organization-wide trail (requires Organizations) | `bool` | `false` | no |
| log_retention_days | Number of days to retain CloudTrail logs in S3 | `number` | `null` | no |
| s3_bucket_name | S3 bucket name for CloudTrail logs (created if create_s3_bucket is true) | `string` | `null` | no |
| s3_key_prefix | S3 key prefix for CloudTrail logs | `string` | `"cloudtrail"` | no |
| s3_kms_key_id | KMS key ARN for encrypting CloudTrail logs in S3 | `string` | `null` | no |
| sns_topic_arn | SNS topic ARN for CloudTrail notifications | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | CloudTrail trail ARN |
| cloudwatch_log_group_arn | CloudWatch log group ARN |
| cloudwatch_log_group_name | CloudWatch log group name |
| config | Resolved configuration for this CloudTrail |
| home_region | CloudTrail home region |
| id | CloudTrail trail ID |
| name | CloudTrail trail name |
| s3_bucket_arn | S3 bucket ARN for CloudTrail logs |
| s3_bucket_name | S3 bucket name for CloudTrail logs |
<!-- END_TF_DOCS -->
