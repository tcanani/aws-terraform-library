# Security Group Module

Creates AWS Security Groups with preset configurations for common use cases.

## Features

- Preset types: alb, web, app, database, cache, bastion, custom
- Automatic port configuration based on type
- Source security group references for internal traffic
- CIDR-based rules for external access
- Tier-aware defaults
- Fully customizable via ingress/egress rules

## Usage

### ALB Security Group

```hcl
module "alb_sg" {
  source = "../../modules/regional/security/security-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  type = "alb"
  # Defaults to 0.0.0.0/0 for HTTP/HTTPS
  # allowed_cidr_blocks = ["10.0.0.0/8"]  # Restrict if needed
}
```

### Web/App Security Group

```hcl
module "web_sg" {
  source = "../../modules/regional/security/security-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  type     = "web"
  app_port = 8080

  # Allow traffic from ALB
  source_security_group_ids = [module.alb_sg.id]
}
```

### Database Security Group

```hcl
module "db_sg" {
  source = "../../modules/regional/security/security-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  type            = "database"
  database_engine = "postgresql"  # or mysql, redis

  # Allow traffic from app servers
  source_security_group_ids = [module.web_sg.id]
}
```

### Bastion Security Group

```hcl
module "bastion_sg" {
  source = "../../modules/regional/security/security-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  type = "bastion"
  allowed_cidr_blocks = ["203.0.113.0/24"]  # Your office IP
}
```

### Custom Security Group

```hcl
module "custom_sg" {
  source = "../../modules/regional/security/security-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  type = "custom"

  ingress_rules = [
    {
      description = "Custom app port"
      from_port   = 9000
      to_port     = 9000
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/16"]
    },
    {
      description              = "From another SG"
      from_port                = 443
      to_port                  = 443
      protocol                 = "tcp"
      source_security_group_id = "sg-12345678"
    }
  ]

  # Optional: Restrict egress
  allow_all_egress = false
  egress_rules = [
    {
      description = "HTTPS outbound"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}
```

## Preset Types

| Type | Ports | Source | Use Case |
|------|-------|--------|----------|
| `alb` | 80, 443 | CIDR blocks | Public-facing load balancer |
| `web` | 80, 443, app_port | Security groups | Web servers behind ALB |
| `app` | app_port | Security groups | Application servers |
| `database` | 5432/3306/6379 | Security groups | RDS, Aurora, ElastiCache |
| `cache` | 6379 | Security groups | Redis/ElastiCache |
| `bastion` | 22 | CIDR blocks | Jump host |
| `custom` | User-defined | User-defined | Any custom configuration |

## Database Engines

| Engine | Port |
|--------|------|
| `postgresql` | 5432 |
| `mysql` | 3306 |
| `redis` | 6379 |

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
| tier | Preset tier | `string` | `null` | no |
| type | Security group preset type | `string` | `"custom"` | no |
| description | Security group description | `string` | auto | no |
| app_port | Application port | `number` | `8080` | no |
| database_engine | Database engine (postgresql/mysql/redis) | `string` | `"postgresql"` | no |
| source_security_group_ids | Source SG IDs for ingress | `list(string)` | `[]` | no |
| allowed_cidr_blocks | CIDR blocks for ingress (alb and bastion) | `list(string)` | alb: `["0.0.0.0/0"]`, bastion: none | no |
| ingress_rules | Custom ingress rules | `list(object)` | `[]` | no |
| egress_rules | Custom egress rules | `list(object)` | `null` | no |
| allow_all_egress | Allow all outbound traffic | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Security group ID |
| arn | Security group ARN |
| name | Security group name |
| vpc_id | VPC ID |
| type | Preset type used |
| config | Resolved configuration summary |

## Architecture Pattern

Typical flow for a web application:

```
Internet → ALB (alb_sg) → Web Servers (web_sg) → Database (db_sg)
                ↓
         App Servers (app_sg) → Cache (cache_sg)
```

Each layer only accepts traffic from the previous layer via security group references.
