# Config Rules Module

Sets up AWS Config with a configuration recorder, delivery channel, and managed rules for compliance monitoring.

## Features

- Configuration recorder with customizable recording scope
- S3 delivery channel with configurable frequency
- Tier-based managed rules (3 core to 16+ enterprise)
- Optional IAM role creation
- Organization-level rules support
- SNS notification integration

## Usage

### Basic (with tier)

```hcl
module "config_rules" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/config-rules?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  s3_bucket_name = module.config_bucket.id
}
```

### Enterprise with Organization Rules

```hcl
module "config_rules" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/config-rules?ref=main"

  name        = "myorg"
  environment = "production"
  tier        = "enterprise"

  s3_bucket_name            = module.config_bucket.id
  sns_topic_arn             = module.sns.arn
  enable_organization_rules = true
}
```

### Custom Rules

```hcl
module "config_rules" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/config-rules?ref=main"

  name        = "myapp"
  environment = "production"

  s3_bucket_name = module.config_bucket.id

  managed_rules = [
    {
      name              = "encrypted-volumes"
      source_identifier = "ENCRYPTED_VOLUMES"
    },
    {
      name              = "root-account-mfa-enabled"
      source_identifier = "ROOT_ACCOUNT_MFA_ENABLED"
    },
  ]
}
```

### With Existing IAM Role

```hcl
module "config_rules" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/config-rules?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  s3_bucket_name  = module.config_bucket.id
  create_iam_role = false
  iam_role_arn    = "arn:aws:iam::123456789012:role/existing-config-role"
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Rules | 3 core | 8 rules | 16+ rules |
| Delivery Frequency | 24 hours | 6 hours | 1 hour |
| Organization Rules | No | No | Supported |

### Rules by Tier

**Starter (3 rules):**
- s3-bucket-versioning-enabled
- root-account-mfa-enabled
- encrypted-volumes

**Standard (8 rules):** Starter rules plus:
- iam-password-policy
- rds-instance-public-access-check
- restricted-ssh
- cloudtrail-enabled
- multi-region-cloudtrail-enabled

**Enterprise (16 rules):** Standard rules plus:
- s3-bucket-public-read-prohibited
- s3-bucket-public-write-prohibited
- s3-bucket-ssl-requests-only
- rds-storage-encrypted
- guardduty-enabled-centralized
- securityhub-enabled
- iam-user-mfa-enabled
- vpc-flow-logs-enabled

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
| create_iam_role | Create IAM role for AWS Config recorder | `bool` | `true` | no |
| create_s3_bucket | Create a new S3 bucket for Config delivery channel | `bool` | `false` | no |
| delivery_frequency | Delivery frequency for Config snapshots (overrides tier default) | `string` | `null` | no |
| enable_organization_rules | Enable organization-level Config rules | `bool` | `false` | no |
| iam_role_arn | Existing IAM role ARN for Config recorder (used when create_iam_role is false) | `string` | `null` | no |
| include_global_resource_types | Include global resource types in recording | `bool` | `true` | no |
| managed_rules | List of AWS Config managed rules (overrides tier defaults if provided) | <pre>list(object({<br/>    name                        = string<br/>    source_identifier           = string<br/>    input_parameters            = optional(string)<br/>    maximum_execution_frequency = optional(string)<br/>  }))</pre> | `null` | no |
| recording_all_supported | Record all supported resource types | `bool` | `true` | no |
| s3_bucket_name | S3 bucket name for AWS Config delivery channel (creates new if null) | `string` | `null` | no |
| s3_key_prefix | S3 key prefix for Config delivery | `string` | `"config"` | no |
| sns_topic_arn | SNS topic ARN for Config notifications | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Configuration recorder ARN (not available, returns empty string) |
| config | Resolved configuration for AWS Config |
| id | Configuration recorder ID |
| name | Configuration recorder name |
<!-- END_TF_DOCS -->
