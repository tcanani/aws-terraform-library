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
  source = "path/to/modules/regional/security/guardduty"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  sns_topic_arn = module.alerts.topic_arn
}
```

### Organization Admin

```hcl
module "guardduty" {
  source = "path/to/modules/regional/security/guardduty"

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
