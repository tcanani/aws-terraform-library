# Security Hub Module

Enables AWS Security Hub with configurable security standards, cross-region finding aggregation, and organization-level management.

## Features

- AWS Foundational Security Best Practices
- CIS AWS Foundations Benchmark
- PCI DSS compliance standard
- Cross-region finding aggregation (Enterprise)
- Organization admin account delegation
- Auto-enable for new organization accounts

## Usage

### Basic (with tier)

```hcl
module "security_hub" {
  source = "../../modules/regional/security/security-hub"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with Cross-Region Aggregation

```hcl
module "security_hub" {
  source = "../../modules/regional/security/security-hub"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"
}
```

### Organization Admin

```hcl
module "security_hub" {
  source = "../../modules/regional/security/security-hub"

  name        = "myorg"
  environment = "production"
  tier        = "enterprise"

  enable_organization_admin = true
  admin_account_id          = "123456789012"
}
```

### Custom Standards

```hcl
module "security_hub" {
  source = "../../modules/regional/security/security-hub"

  name        = "myapp"
  environment = "production"

  standards = [
    "arn:aws:securityhub:us-east-1::standards/aws-foundational-security-best-practices/v/1.0.0",
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| AWS Foundational Best Practices | Yes | Yes | Yes |
| CIS Benchmarks | No | Yes | Yes |
| PCI DSS | No | No | Yes |
| Finding Aggregator | No | No | Yes |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| standards | Standard ARNs to enable | `list(string)` | tier default | no |
| enable_finding_aggregator | Enable cross-region aggregation | `bool` | tier default | no |
| aggregator_linking_mode | Aggregator linking mode | `string` | `"ALL_REGIONS"` | no |
| aggregator_specified_regions | Regions for aggregator | `list(string)` | `[]` | no |
| enable_organization_admin | Enable org admin delegation | `bool` | `false` | no |
| admin_account_id | Admin account ID | `string` | `null` | no |
| auto_enable_new_accounts | Auto-enable for new accounts | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Security Hub account ID |
| arn | Security Hub ARN |
| name | Security Hub name |
| config | Resolved configuration (standards_subscriptions, finding_aggregator_enabled) |

## Notes

### Standard ARNs

Standard ARNs are region-specific. The module automatically builds the correct ARNs using the current region and partition. When providing custom `standards`, use the full ARN format.

### Organization Setup

To use organization features, Security Hub must first be enabled in the management account, then the admin account can be delegated.
