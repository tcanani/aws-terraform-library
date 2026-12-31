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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/waf?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/waf?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/waf?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/waf?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/waf?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/waf?ref=main"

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

## Notes

- **Scope**: Use `REGIONAL` for ALB, API Gateway, AppSync. Use `CLOUDFRONT` for CloudFront distributions.
- **CloudFront**: WAF for CloudFront must be created in us-east-1.
- **Bot Control**: Has additional costs and is recommended for enterprise workloads.
- **Rate Limiting**: Counts requests per 5-minute window per IP address.
- **Rule Priority**: Lower numbers = higher priority. IP allowlist runs first.
- **Capacity**: WAF has a capacity limit of 5000 units. Complex rules consume more units.

## File Uploads

The AWS Common Rule Set blocks every request body over 8 KB, which includes most file uploads. If the application receives files, let that rule only count:

```hcl
common_rules_to_count = ["SizeRestrictions_BODY"]
```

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
| bot_control_inspection_level | Bot Control inspection level: COMMON or TARGETED | `string` | `"COMMON"` | no |
| common_rules_to_count | Rules of the AWS Common Rule Set that only count requests instead of blocking them. SizeRestrictions_BODY blocks every body over 8 KB, which includes most file uploads | `set(string)` | `[]` | no |
| custom_rules | List of custom WAF rules | <pre>list(object({<br/>    name     = string<br/>    priority = number<br/>    action   = string # allow, block, count<br/><br/>    # Statement type (only one should be set)<br/>    byte_match_statement = optional(object({<br/>      field_to_match = object({<br/>        type = string # body, headers, method, query_string, single_header, single_query_argument, uri_path<br/>        name = optional(string)<br/>      })<br/>      positional_constraint = string # EXACTLY, STARTS_WITH, ENDS_WITH, CONTAINS, CONTAINS_WORD<br/>      search_string         = string<br/>      text_transformations = list(object({<br/>        priority = number<br/>        type     = string # NONE, COMPRESS_WHITE_SPACE, HTML_ENTITY_DECODE, LOWERCASE, CMD_LINE, URL_DECODE<br/>      }))<br/>    }))<br/><br/>    regex_match_statement = optional(object({<br/>      field_to_match = object({<br/>        type = string<br/>        name = optional(string)<br/>      })<br/>      regex_string = string<br/>      text_transformations = list(object({<br/>        priority = number<br/>        type     = string<br/>      }))<br/>    }))<br/>  }))</pre> | `[]` | no |
| default_action | Default action for requests not matching any rule (allow or block) | `string` | `"allow"` | no |
| description | Description for the Web ACL | `string` | `null` | no |
| enable_bot_control | Enable AWS Bot Control (overrides tier default) | `bool` | `null` | no |
| enable_common_rules | Enable AWS Common Rule Set (overrides tier default) | `bool` | `null` | no |
| enable_known_bad_inputs | Enable AWS Known Bad Inputs Rule Set (overrides tier default) | `bool` | `null` | no |
| enable_linux_rules | Enable AWS Linux Operating System Rule Set | `bool` | `false` | no |
| enable_php_rules | Enable AWS PHP Application Rule Set | `bool` | `false` | no |
| enable_rate_limiting | Enable rate limiting rule (overrides tier default) | `bool` | `null` | no |
| enable_sql_injection | Enable AWS SQL Injection Rule Set (overrides tier default) | `bool` | `null` | no |
| enable_wordpress_rules | Enable AWS WordPress Application Rule Set | `bool` | `false` | no |
| geo_allowlist | List of country codes to allow (blocks all others if set) | `list(string)` | `[]` | no |
| geo_blocklist | List of country codes to block (ISO 3166-1 alpha-2) | `list(string)` | `[]` | no |
| ip_allowlist | List of IP addresses/CIDRs to always allow | `list(string)` | `[]` | no |
| ip_blocklist | List of IP addresses/CIDRs to always block | `list(string)` | `[]` | no |
| log_destination_arns | List of log destination ARNs (CloudWatch Log Group, S3 bucket, or Kinesis Firehose) | `list(string)` | `[]` | no |
| logging_enabled | Enable WAF logging (overrides tier default) | `bool` | `null` | no |
| logging_filter | Filter for logging (default logs all) | <pre>object({<br/>    default_behavior = string # KEEP or DROP<br/>    filters = optional(list(object({<br/>      behavior    = string # KEEP or DROP<br/>      requirement = string # MEETS_ALL or MEETS_ANY<br/>      conditions = list(object({<br/>        action_condition = optional(object({<br/>          action = string # ALLOW, BLOCK, COUNT<br/>        }))<br/>        label_name_condition = optional(object({<br/>          label_name = string<br/>        }))<br/>      }))<br/>    })), [])<br/>  })</pre> | <pre>{<br/>  "default_behavior": "KEEP",<br/>  "filters": []<br/>}</pre> | no |
| rate_limit | Maximum requests per 5 minutes from a single IP (overrides tier default) | `number` | `null` | no |
| rate_limit_action | Action when rate limit is exceeded (block or count) | `string` | `"block"` | no |
| resource_arns | List of resource ARNs to associate with the Web ACL (ALB, API Gateway, AppSync) | `list(string)` | `[]` | no |
| scope | WAF scope: REGIONAL (ALB, API Gateway) or CLOUDFRONT | `string` | `"REGIONAL"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Web ACL ARN |
| capacity | Web ACL capacity units used |
| config | Resolved configuration for this WAF |
| id | Web ACL ID |
| ip_allowlist_arn | IP allowlist ARN |
| ip_blocklist_arn | IP blocklist ARN |
| name | Web ACL name |
| web_acl_arn | Web ACL ARN (alias) |
| web_acl_id | Web ACL ID (alias) |
<!-- END_TF_DOCS -->
