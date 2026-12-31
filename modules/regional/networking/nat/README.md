# NAT Gateway Module

Creates NAT Gateway(s) with configurable deployment strategies for high availability.

## Features

- Three deployment strategies: single, ha, per_az
- Automatic Elastic IP allocation
- Routes for private subnets (and optionally data subnets)
- Tier-based configuration (starter/standard/enterprise)
- Cost optimization through strategy selection

## Usage

### Basic (with tier)

```hcl
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}

module "nat" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/nat?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids
}
```

### Custom strategy

```hcl
module "nat" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/nat?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  # Override to use HA even on starter tier
  strategy = "ha"

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids
}
```

### With data subnet NAT access

```hcl
module "nat" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/nat?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids

  # Enable NAT for data subnets (for RDS/ElastiCache updates)
  enable_data_subnet_nat = true
  data_route_table_ids   = module.vpc.data_route_table_ids
}
```

### Disabled (public-only workloads)

```hcl
module "nat" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/nat?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  enabled = false

  vpc_id                  = module.vpc.id
  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids
}
```

## Strategies

| Strategy | NAT Count | Use Case | Monthly Cost* |
|----------|-----------|----------|---------------|
| `single` | 1 | Dev/staging, cost-sensitive | ~$32 |
| `ha` | 2 | Production with basic HA | ~$64 |
| `per_az` | 1 per AZ | Mission-critical, max resilience | ~$96 (3 AZs) |

*Estimated NAT Gateway hourly costs only, excludes data processing charges.

## Tier Defaults

| Tier | Strategy | NAT Count (3 AZs) |
|------|----------|-------------------|
| Starter | single | 1 |
| Standard | ha | 2 |
| Enterprise | per_az | 3 |

## Route Distribution

How private route tables are mapped to NAT Gateways:

- **single**: All route tables → NAT 0
- **ha**: Route tables distributed round-robin across 2 NATs
- **per_az**: Each route table → corresponding NAT (1:1)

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
| private_route_table_ids | List of private route table IDs to add NAT routes | `list(string)` | n/a | yes |
| public_subnet_ids | List of public subnet IDs for NAT Gateway placement | `list(string)` | n/a | yes |
| vpc_id | VPC ID where NAT Gateway(s) will be created | `string` | n/a | yes |
| data_route_table_ids | List of data route table IDs to add NAT routes (optional) | `list(string)` | `[]` | no |
| enable_data_subnet_nat | Whether to add NAT routes to data subnets | `bool` | `false` | no |
| enabled | Whether to create NAT Gateway(s). Set to false for public-only workloads | `bool` | `true` | no |
| strategy | NAT Gateway strategy: single (1 NAT), ha (2 NATs), per_az (1 per AZ) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | NAT Gateway ARN (first one, for single NAT setups) |
| arns | List of NAT Gateway ARNs |
| config | Resolved configuration for NAT Gateways |
| eip_ids | List of Elastic IP allocation IDs |
| eip_public_ips | List of Elastic IP public addresses |
| id | NAT Gateway ID (first one, for single NAT setups) |
| ids | List of NAT Gateway IDs |
| name | NAT Gateway name prefix |
| nat_count | Number of NAT Gateways created |
| public_ips | List of NAT Gateway public IPs (alias for eip_public_ips) |
| strategy | NAT Gateway strategy used |
<!-- END_TF_DOCS -->
