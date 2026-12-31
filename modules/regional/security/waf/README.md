# WAF Module

Terraform module for creating AWS WAFv2 Web ACLs with tier-based configuration, supporting AWS Managed Rules, rate limiting, geo blocking, and custom rules.

## Features

- **Tier-based Configuration**: Preset configurations for starter (none), standard (managed rules), and enterprise (full + bot control)
- **AWS Managed Rules**: Common Rule Set, SQL Injection, Known Bad Inputs, and more
- **Bot Control**: AWS Bot Control with configurable inspection levels
- **Rate Limiting**: IP-based rate limiting with configurable thresholds
- **IP Allow/Block Lists**: Custom IP sets for allowlisting and blocklisting
- **Geo Restrictions**: Block or allow specific countries
- **Custom Rules**: Support for custom byte match and regex rules
- **Logging**: Optional logging to CloudWatch, S3, or Kinesis Firehose

## Usage

### Standard Tier (ALB)

```hcl
module "waf" {
  source = "path/to/modules/regional/security/waf"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  scope        = "REGIONAL"
  resource_arns = [module.alb.arn]

  # Logging
  log_destination_arns = [aws_cloudwatch_log_group.waf.arn]
}
```

### Enterprise Tier (with Bot Control)

```hcl
module "waf" {
  source = "path/to/modules/regional/security/waf"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  scope        = "REGIONAL"
  resource_arns = [module.alb.arn]

  # Bot Control settings
  bot_control_inspection_level = "TARGETED"

  # Stricter rate limit
  rate_limit = 500

  # Logging
  log_destination_arns = [aws_cloudwatch_log_group.waf.arn]
}
```

### CloudFront WAF

```hcl
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "waf_cloudfront" {
  source = "path/to/modules/regional/security/waf"

  providers = {
    aws = aws.us_east_1
  }

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  scope = "CLOUDFRONT"
  # Note: CloudFront association is done in the CloudFront distribution
}
```

### With IP Allowlist/Blocklist

```hcl
module "waf" {
  source = "path/to/modules/regional/security/waf"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  scope        = "REGIONAL"
  resource_arns = [module.alb.arn]

  # Office IPs always allowed
  ip_allowlist = [
    "203.0.113.0/24",
    "198.51.100.50/32",
  ]

  # Known bad actors blocked
  ip_blocklist = [
    "192.0.2.0/24",
  ]
}
```

### With Geo Restrictions

```hcl
module "waf" {
  source = "path/to/modules/regional/security/waf"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  scope        = "REGIONAL"
  resource_arns = [module.alb.arn]

  # Block specific countries
  geo_blocklist = ["RU", "CN", "KP"]

  # OR allow only specific countries
  # geo_allowlist = ["US", "CA", "BR"]
}
```

### Custom Rules

```hcl
module "waf" {
  source = "path/to/modules/regional/security/waf"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  scope        = "REGIONAL"
  resource_arns = [module.alb.arn]

  custom_rules = [
    {
      name     = "block-bad-ua"
      priority = 1
      action   = "block"
      byte_match_statement = {
        field_to_match = {
          type = "single_header"
          name = "user-agent"
        }
        positional_constraint = "CONTAINS"
        search_string         = "BadBot"
        text_transformations = [
          { priority = 0, type = "LOWERCASE" }
        ]
      }
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Common Rules | Yes | Yes | Yes |
| Known Bad Inputs | Yes | Yes | Yes |
| SQL Injection | No | Yes | Yes |
| Bot Control | No | No | Yes |
| Rate Limiting | Yes | Yes | Yes |
| Rate Limit | 2000/5min | 2000/5min | 1000/5min |
| Logging | No | Yes | Yes |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| scope | WAF scope (REGIONAL or CLOUDFRONT) | `string` | `"REGIONAL"` | no |
| description | Web ACL description | `string` | `null` | no |
| default_action | Default action (allow or block) | `string` | `"allow"` | no |
| enable_common_rules | Enable AWS Common Rule Set | `bool` | `null` | no |
| enable_known_bad_inputs | Enable Known Bad Inputs Rule Set | `bool` | `null` | no |
| enable_sql_injection | Enable SQL Injection Rule Set | `bool` | `null` | no |
| enable_linux_rules | Enable Linux Rule Set | `bool` | `false` | no |
| enable_php_rules | Enable PHP Rule Set | `bool` | `false` | no |
| enable_wordpress_rules | Enable WordPress Rule Set | `bool` | `false` | no |
| enable_bot_control | Enable Bot Control | `bool` | `null` | no |
| bot_control_inspection_level | Bot Control level (COMMON or TARGETED) | `string` | `"COMMON"` | no |
| enable_rate_limiting | Enable rate limiting | `bool` | `null` | no |
| rate_limit | Max requests per 5 minutes | `number` | `null` | no |
| rate_limit_action | Rate limit action (block or count) | `string` | `"block"` | no |
| ip_allowlist | IPs to always allow | `list(string)` | `[]` | no |
| ip_blocklist | IPs to always block | `list(string)` | `[]` | no |
| geo_blocklist | Countries to block | `list(string)` | `[]` | no |
| geo_allowlist | Countries to allow (blocks others) | `list(string)` | `[]` | no |
| custom_rules | Custom WAF rules | `list(object)` | `[]` | no |
| logging_enabled | Enable logging | `bool` | `null` | no |
| log_destination_arns | Log destination ARNs | `list(string)` | `[]` | no |
| resource_arns | Resources to associate | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Web ACL ID |
| arn | Web ACL ARN |
| name | Web ACL name |
| web_acl_id | Web ACL ID (alias) |
| web_acl_arn | Web ACL ARN (alias) |
| capacity | Web ACL capacity units used |
| ip_allowlist_arn | IP allowlist ARN |
| ip_blocklist_arn | IP blocklist ARN |
| config | Resolved configuration summary |

## Notes

- **Scope**: Use `REGIONAL` for ALB, API Gateway, AppSync. Use `CLOUDFRONT` for CloudFront distributions.
- **CloudFront**: WAF for CloudFront must be created in us-east-1.
- **Bot Control**: Has additional costs and is recommended for enterprise workloads.
- **Rate Limiting**: Counts requests per 5-minute window per IP address.
- **Rule Priority**: Lower numbers = higher priority. IP allowlist runs first.
- **Capacity**: WAF has a capacity limit of 5000 units. Complex rules consume more units.
