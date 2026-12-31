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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/security/security-group?ref=main"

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

## Architecture Pattern

Typical flow for a web application:

```
Internet → ALB (alb_sg) → Web Servers (web_sg) → Database (db_sg)
                ↓
         App Servers (app_sg) → Cache (cache_sg)
```

Each layer only accepts traffic from the previous layer via security group references.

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
| vpc_id | VPC ID where security group will be created | `string` | n/a | yes |
| allow_all_egress | Allow all outbound traffic (overrides tier default if provided) | `bool` | `null` | no |
| allowed_cidr_blocks | List of CIDR blocks for ingress rules (used by alb and bastion presets). When null, alb is open to the internet and bastion accepts no SSH | `list(string)` | `null` | no |
| app_port | Application port (used by web and app presets) | `number` | `8080` | no |
| database_engine | Database engine for database preset: postgresql, mysql, or redis | `string` | `"postgresql"` | no |
| description | Security group description | `string` | `null` | no |
| egress_cidr_blocks | CIDR blocks for default egress rule (when allow_all_egress is true) | `list(string)` | <pre>[<br/>  "0.0.0.0/0"<br/>]</pre> | no |
| egress_rules | List of custom egress rules (overrides default egress) | <pre>list(object({<br/>    description                   = optional(string, "")<br/>    from_port                     = number<br/>    to_port                       = number<br/>    protocol                      = string<br/>    cidr_blocks                   = optional(list(string), [])<br/>    ipv6_cidr_blocks              = optional(list(string), [])<br/>    destination_security_group_id = optional(string, null)<br/>  }))</pre> | `null` | no |
| ingress_rules | List of custom ingress rules | <pre>list(object({<br/>    description              = optional(string, "")<br/>    from_port                = number<br/>    to_port                  = number<br/>    protocol                 = string<br/>    cidr_blocks              = optional(list(string), [])<br/>    ipv6_cidr_blocks         = optional(list(string), [])<br/>    source_security_group_id = optional(string, null)<br/>    self                     = optional(bool, false)<br/>  }))</pre> | `[]` | no |
| source_security_group_ids | List of source security group IDs for ingress rules (used by presets) | `list(string)` | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| type | Security group type preset: alb, web, app, database, cache, bastion, or custom | `string` | `"custom"` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Security group ARN |
| config | Resolved configuration for this security group |
| description | Security group description |
| id | Security group ID |
| name | Security group name |
| owner_id | Owner ID (AWS account ID) |
| type | Security group type (preset used) |
| vpc_id | VPC ID where security group was created |
<!-- END_TF_DOCS -->
