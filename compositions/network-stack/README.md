# Network Stack Composition

Terraform composition that combines VPC, NAT Gateway, and Security Groups into a complete network foundation.

## What's Included

- **VPC** with public, private, and data subnets across multiple AZs
- **NAT Gateway** with configurable strategy (single, HA, per-AZ)
- **Security Groups** for ALB, application, database, cache, and bastion
- **VPC Flow Logs** for network monitoring

## Usage

### Starter Tier

```hcl
module "network" {
  source = "path/to/compositions/network-stack"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"  # 2 AZs, single NAT

  vpc_cidr = "10.0.0.0/16"
}
```

### Standard Tier

```hcl
module "network" {
  source = "path/to/compositions/network-stack"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"  # 3 AZs, HA NAT

  vpc_cidr = "10.0.0.0/16"
}
```

### Enterprise Tier

```hcl
module "network" {
  source = "path/to/compositions/network-stack"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"  # 3 AZs, NAT per AZ

  vpc_cidr = "10.0.0.0/16"

  # Enable bastion for secure access
  create_bastion_security_group = true
  bastion_allowed_cidrs         = ["203.0.113.0/24"]  # Office IP
}
```

### Custom Configuration

```hcl
module "network" {
  source = "path/to/compositions/network-stack"

  name        = "myapp"
  environment = "production"

  vpc_cidr           = "172.16.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]  # Custom AZs
  nat_strategy       = "ha"  # Override tier default

  # Select which security groups to create
  create_alb_security_group      = true
  create_app_security_group      = true
  create_database_security_group = true
  create_cache_security_group    = false  # No cache needed
  create_bastion_security_group  = false
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| AZ Count | 2 | 3 | 3 |
| NAT Strategy | single | ha | per_az |
| NAT Cost | ~$32/mo | ~$64/mo | ~$96/mo |

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                          VPC                                 │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐          │
│  │   AZ-1a     │  │   AZ-1b     │  │   AZ-1c     │          │
│  │             │  │             │  │             │          │
│  │  ┌───────┐  │  │  ┌───────┐  │  │  ┌───────┐  │          │
│  │  │Public │  │  │  │Public │  │  │  │Public │  │          │
│  │  │Subnet │  │  │  │Subnet │  │  │  │Subnet │  │          │
│  │  └───┬───┘  │  │  └───┬───┘  │  │  └───┬───┘  │          │
│  │      │ NAT  │  │      │ NAT  │  │      │ NAT  │          │
│  │  ┌───┴───┐  │  │  ┌───┴───┐  │  │  ┌───┴───┐  │          │
│  │  │Private│  │  │  │Private│  │  │  │Private│  │          │
│  │  │Subnet │  │  │  │Subnet │  │  │  │Subnet │  │          │
│  │  └───────┘  │  │  └───────┘  │  │  └───────┘  │          │
│  │  ┌───────┐  │  │  ┌───────┐  │  │  ┌───────┐  │          │
│  │  │ Data  │  │  │  │ Data  │  │  │  │ Data  │  │          │
│  │  │Subnet │  │  │  │Subnet │  │  │  │Subnet │  │          │
│  │  └───────┘  │  │  └───────┘  │  │  └───────┘  │          │
│  └─────────────┘  └─────────────┘  └─────────────┘          │
└─────────────────────────────────────────────────────────────┘
```

## Security Group Chain

```
Internet → ALB SG → App SG → Database SG
                  ↘        ↘ Cache SG
```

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
| tier | Preset tier | `string` | `"standard"` | no |
| vpc_cidr | VPC CIDR block | `string` | `"10.0.0.0/16"` | no |
| availability_zones | List of AZs | `list(string)` | `null` | no |
| nat_strategy | NAT strategy | `string` | `null` | no |
| enable_flow_logs | Enable VPC flow logs | `bool` | `true` | no |
| flow_logs_retention_days | Flow logs retention | `number` | `14` | no |
| create_alb_security_group | Create ALB SG | `bool` | `true` | no |
| create_app_security_group | Create App SG | `bool` | `true` | no |
| create_database_security_group | Create DB SG | `bool` | `true` | no |
| create_cache_security_group | Create Cache SG | `bool` | `true` | no |
| create_bastion_security_group | Create Bastion SG | `bool` | `false` | no |
| bastion_allowed_cidrs | Allowed CIDRs for bastion | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | VPC ID |
| vpc_cidr | VPC CIDR block |
| public_subnet_ids | Public subnet IDs |
| private_subnet_ids | Private subnet IDs |
| data_subnet_ids | Data subnet IDs |
| nat_gateway_ids | NAT Gateway IDs |
| nat_public_ips | NAT Gateway public IPs |
| alb_security_group_id | ALB security group ID |
| app_security_group_id | Application security group ID |
| database_security_group_id | Database security group ID |
| cache_security_group_id | Cache security group ID |
| bastion_security_group_id | Bastion security group ID |
| security_group_ids | Map of all security group IDs |
| availability_zones | Availability zones used |
| config | Resolved configuration summary |
