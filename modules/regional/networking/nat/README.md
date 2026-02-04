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
  source = "../../modules/regional/networking/vpc"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}

module "nat" {
  source = "../../modules/regional/networking/nat"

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
  source = "../../modules/regional/networking/nat"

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
  source = "../../modules/regional/networking/nat"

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
  source = "../../modules/regional/networking/nat"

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
| vpc_id | VPC ID | `string` | n/a | yes |
| public_subnet_ids | Public subnet IDs for NAT placement | `list(string)` | n/a | yes |
| private_route_table_ids | Private route table IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| strategy | NAT strategy (single/ha/per_az) | `string` | tier default | no |
| enabled | Create NAT Gateway(s) | `bool` | `true` | no |
| enable_data_subnet_nat | Add NAT routes to data subnets | `bool` | `false` | no |
| data_route_table_ids | Data route table IDs | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | NAT Gateway ID (first one) |
| ids | List of all NAT Gateway IDs |
| arn | NAT Gateway ARN (first one) |
| arns | List of all NAT Gateway ARNs |
| public_ips | List of NAT Gateway public IPs |
| eip_ids | List of Elastic IP allocation IDs |
| nat_count | Number of NAT Gateways created |
| strategy | Strategy used |
| config | Resolved configuration summary |
