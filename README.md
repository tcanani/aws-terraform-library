# AWS Terraform Library

Biblioteca modular de Infrastructure as Code para AWS com sistema de tiers e suporte a standalone/multi-account.

## Features

- **Sistema de Tiers:** Starter (~$200/mo), Standard (~$650/mo), Enterprise (~$2000/mo)
- **Customizacao Granular:** Use tiers como base ou configure cada feature individualmente
- **Account Modes:** Standalone (single account) ou Multi-Account (AWS Organizations)
- **Multi-Region:** Suporte a failover e disaster recovery (Enterprise tier)
- **Security-First:** Encryption, WAF, GuardDuty, CloudTrail por padrao

## Quick Start

### Standalone - Starter Tier

```hcl
module "infrastructure" {
  source = "github.com/thiagocanani/aws-terraform-library//blueprints/standalone-web-app"

  name        = "my-app"
  environment = "production"
  tier        = "starter"

  domain_name = "myapp.com"
}
```

### Standalone - Custom Configuration

```hcl
module "infrastructure" {
  source = "github.com/thiagocanani/aws-terraform-library//blueprints/standalone-web-app"

  name        = "my-app"
  environment = "production"
  tier        = "starter"

  # Override specific features
  rds_multi_az = true  # Upgrade database to Multi-AZ
  enable_waf   = true  # Add WAF protection

  domain_name = "myapp.com"
}
```

## Tiers Comparison

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Monthly Cost | ~$200 | ~$650 | ~$2000 |
| VPC AZs | 2 | 3 | 3 |
| NAT Gateway | 1 (shared) | 2 (HA) | 3 (per-AZ) |
| RDS | Single-AZ | Multi-AZ | Multi-AZ + Replica |
| Redis | 1 node | HA (2 nodes) | Cluster |
| WAF | No | Managed Rules | Full + Bot Control |
| Multi-Region | No | No | Yes (failover) |

## Structure

```
aws-terraform-library/
|
+-- modules/           # Atomic building blocks
|   +-- global/        # IAM, Route53, CloudFront
|   +-- regional/      # VPC, EC2, RDS, etc.
|   +-- cross-region/  # Replication, failover
|
+-- compositions/      # Common module combinations
+-- blueprints/        # Complete architectures
+-- presets/           # Tier configurations
+-- examples/          # Usage examples
```

## Requirements

- Terraform >= 1.14.0
- AWS Provider >= 6.0, < 7.0
- AWS Account with appropriate permissions

## Documentation

- [Getting Started](docs/getting-started.md)
- [Tier Comparison](docs/tier-comparison.md)
- [Architecture](docs/architecture.md)
- [PRD](docs/prd.md)

## License

Proprietary - Copyright 2026 Thiago Canani / 56Bit Ltd. All rights reserved.
