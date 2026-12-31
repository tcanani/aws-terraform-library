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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-hub?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with Cross-Region Aggregation

```hcl
module "security_hub" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-hub?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"
}
```

### Organization Admin

```hcl
module "security_hub" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-hub?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-hub?ref=main"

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

## Notes

### Standard ARNs

Standard ARNs are region-specific. The module automatically builds the correct ARNs using the current region and partition. When providing custom `standards`, use the full ARN format.

### Organization Setup

To use organization features, Security Hub must first be enabled in the management account, then the admin account can be delegated.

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
| admin_account_id | AWS account ID to designate as Security Hub admin | `string` | `null` | no |
| aggregator_linking_mode | Finding aggregator linking mode: ALL_REGIONS, ALL_REGIONS_EXCEPT_SPECIFIED, or SPECIFIED_REGIONS | `string` | `"ALL_REGIONS"` | no |
| aggregator_specified_regions | List of regions for finding aggregator (used with ALL_REGIONS_EXCEPT_SPECIFIED or SPECIFIED_REGIONS) | `list(string)` | `[]` | no |
| auto_enable_new_accounts | Auto-enable Security Hub for new organization accounts | `bool` | `true` | no |
| enable_finding_aggregator | Enable cross-region finding aggregation (overrides tier default) | `bool` | `null` | no |
| enable_organization_admin | Enable organization admin account delegation | `bool` | `false` | no |
| standards | List of security standard ARN suffixes to enable (overrides tier defaults if provided) | `list(string)` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Security Hub ARN |
| config | Resolved configuration for Security Hub |
| id | Security Hub account ID |
| name | Security Hub name |
<!-- END_TF_DOCS -->
