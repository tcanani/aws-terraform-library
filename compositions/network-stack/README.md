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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/network-stack?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"  # 2 AZs, single NAT

  vpc_cidr = "10.0.0.0/16"
}
```

### Standard Tier

```hcl
module "network" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/network-stack?ref=main"

  name        = "myapp"
  environment = "staging"
  tier        = "standard"  # 3 AZs, HA NAT

  vpc_cidr = "10.0.0.0/16"
}
```

### Enterprise Tier

```hcl
module "network" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/network-stack?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/network-stack?ref=main"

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
| app_port | Application port for the app security group ingress rule | `number` | `80` | no |
| availability_zones | List of availability zones (if null, uses tier default count) | `list(string)` | `null` | no |
| bastion_allowed_cidrs | CIDRs allowed to access bastion | `list(string)` | `[]` | no |
| create_alb_security_group | Create ALB security group | `bool` | `true` | no |
| create_app_security_group | Create application security group | `bool` | `true` | no |
| create_bastion_security_group | Create bastion security group | `bool` | `false` | no |
| create_cache_security_group | Create cache security group | `bool` | `true` | no |
| create_database_security_group | Create database security group | `bool` | `true` | no |
| enable_dns_hostnames | Enable DNS hostnames in VPC | `bool` | `true` | no |
| enable_dns_support | Enable DNS support in VPC | `bool` | `true` | no |
| enable_flow_logs | Enable VPC flow logs | `bool` | `true` | no |
| flow_logs_retention_days | Flow logs retention in days | `number` | `14` | no |
| nat_strategy | NAT strategy (overrides tier default): single, ha, per_az | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| vpc_cidr | VPC CIDR block | `string` | `"10.0.0.0/16"` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_security_group_id | ALB security group ID |
| app_security_group_id | Application security group ID |
| availability_zones | Availability zones used |
| bastion_security_group_id | Bastion security group ID |
| cache_security_group_id | Cache security group ID |
| config | Resolved configuration for this network stack |
| data_subnet_cidrs | Data subnet CIDR blocks |
| data_subnet_ids | Data subnet IDs |
| database_security_group_id | Database security group ID |
| nat_gateway_ids | NAT Gateway IDs |
| nat_public_ips | NAT Gateway public IPs |
| private_route_table_ids | Private route table IDs |
| private_subnet_cidrs | Private subnet CIDR blocks |
| private_subnet_ids | Private subnet IDs |
| public_route_table_id | Public route table ID |
| public_subnet_cidrs | Public subnet CIDR blocks |
| public_subnet_ids | Public subnet IDs |
| security_group_ids | Map of all security group IDs |
| vpc_cidr | VPC CIDR block |
| vpc_id | VPC ID |
<!-- END_TF_DOCS -->
