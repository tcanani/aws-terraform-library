# GuardDuty Module

Enables Amazon GuardDuty threat detection with configurable protection features and organization integration.

## Features

- GuardDuty detector with tier-based protection levels
- S3 protection (data event monitoring)
- EBS malware protection
- Runtime monitoring for EC2
- Lambda network activity monitoring
- Organization delegated administrator setup
- Member account management
- EventBridge → SNS notifications with severity filtering

## Usage

### Standalone

```hcl
module "guardduty" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/guardduty?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  sns_topic_arn = module.alerts.topic_arn
}
```

### Organization Admin

```hcl
module "guardduty" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/guardduty?ref=main"

  name        = "mycompany"
  environment = "production"
  tier        = "enterprise"

  is_organization_admin = true
  admin_account_id      = "123456789012"

  member_account_ids = {
    "111111111111" = "dev@mycompany.com"
    "222222222222" = "prod@mycompany.com"
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| S3 Protection | No | Yes | Yes |
| Malware Protection | No | No | Yes |
| Runtime Monitoring | No | No | Yes |
| Lambda Protection | No | No | Yes |
| Finding Frequency | 6 hours | 1 hour | 15 minutes |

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
| admin_account_id | Account ID to designate as GuardDuty delegated administrator | `string` | `null` | no |
| auto_enable_members | Automatically enable GuardDuty for new organization members | `bool` | `true` | no |
| enable_eks_runtime_monitoring | Enable EKS runtime monitoring (requires enable_runtime_monitoring) | `bool` | `null` | no |
| enable_lambda_protection | Enable Lambda function network activity monitoring | `bool` | `null` | no |
| enable_malware_protection | Enable EBS malware scanning | `bool` | `null` | no |
| enable_runtime_monitoring | Enable runtime monitoring for EC2 instances | `bool` | `null` | no |
| enable_s3_protection | Enable S3 data event monitoring | `bool` | `null` | no |
| finding_publishing_frequency | Frequency of finding notifications: FIFTEEN_MINUTES, ONE_HOUR, SIX_HOURS | `string` | `null` | no |
| is_organization_admin | Register this account as the GuardDuty delegated administrator | `bool` | `false` | no |
| member_account_ids | Map of member account IDs to their email addresses | `map(string)` | `{}` | no |
| notification_severity_filter | Minimum severity for SNS notifications: LOW, MEDIUM, HIGH | `string` | `"MEDIUM"` | no |
| sns_topic_arn | SNS topic ARN for GuardDuty finding notifications | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| account_id | AWS account ID where GuardDuty is enabled |
| arn | GuardDuty detector ARN |
| config | Resolved configuration for this GuardDuty detector |
| id | GuardDuty detector ID |
| name | GuardDuty detector name |
<!-- END_TF_DOCS -->
