# Route 53 Zones Module

Manages Route 53 hosted zones (public and private) with optional query logging and DNSSEC support via tier-based configuration.

## Features

- Public hosted zone creation with `for_each`
- Private hosted zone creation with VPC associations
- Query logging to CloudWatch Logs (tier-controlled)
- Configurable log retention per tier
- CloudWatch log resource policy for Route 53
- Standard tier-based configuration system

## Usage

### Basic with Tier

```hcl
module "dns_zones" {
  source = "path/to/modules/global/dns/route53-zones"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  public_zones = {
    "example.com" = {
      comment = "Main domain"
    }
    "example.io" = {}
  }
}
```

### Private Zones

```hcl
module "dns_zones" {
  source = "path/to/modules/global/dns/route53-zones"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  public_zones = {
    "example.com" = {
      comment = "Public domain"
    }
  }

  private_zones = {
    "internal.example.com" = {
      comment = "Internal services"
      vpc_ids = [module.vpc_primary.id, module.vpc_secondary.id]
    }
  }
}
```

### Advanced (Custom Configuration)

```hcl
module "dns_zones" {
  source = "path/to/modules/global/dns/route53-zones"

  name        = "myapp"
  environment = "production"

  # Custom overrides (no tier)
  enable_query_logging     = true
  query_log_retention_days = 60

  public_zones = {
    "example.com" = {
      comment = "Primary domain"
    }
  }

  private_zones = {
    "corp.example.com" = {
      comment = "Corporate internal"
      vpc_ids = ["vpc-abc123"]
    }
  }

  tags = {
    Team = "platform"
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Query Logging | Disabled | Enabled | Enabled |
| Log Retention | 7 days | 30 days | 90 days |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| name | Name prefix for all resources | `string` | - | yes |
| environment | Environment name (dev/staging/production) | `string` | - | yes |
| tier | Preset tier or null for custom | `string` | `null` | no |
| public_zones | Map of public hosted zones (key = domain name) | `map(object({comment=optional(string)}))` | `{}` | no |
| private_zones | Map of private hosted zones (key = domain name) | `map(object({comment=optional(string), vpc_ids=list(string)}))` | `{}` | no |
| enable_query_logging | Enable Route 53 query logging (tier-resolved) | `bool` | `null` | no |
| query_log_retention_days | CloudWatch Logs retention in days (tier-resolved) | `number` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | First public zone ID (or first private zone ID) |
| arn | First public zone ARN (or first private zone ARN) |
| name | First public zone name (or first private zone name) |
| public_zone_ids | Map of domain name to public zone ID |
| public_zone_name_servers | Map of domain name to public zone name servers |
| private_zone_ids | Map of domain name to private zone ID |
| config | Resolved tier configuration |
