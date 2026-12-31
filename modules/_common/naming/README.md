# Naming Module

Standardizes resource naming across the library using a consistent pattern: `{project}-{environment}-{resource}`.

## Features

- Consistent naming convention for all AWS resources
- Single prefix generation from project name and environment
- Pre-built names for common resource types (VPC, ALB, RDS, S3, etc.)
- Input validation for project name format and environment values
- Configurable S3 suffix for globally unique bucket names

## Usage

### Basic

```hcl
module "naming" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/naming?ref=main"

  project_name = "myapp"
  environment  = "production"
}

# Use generated names in other modules
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = module.naming.vpc_name  # "myapp-production-vpc"
  }
}
```

### With S3 suffix

```hcl
module "naming" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/naming?ref=main"

  project_name = "myapp"
  environment  = "production"
  s3_suffix    = "assets-us-east-1"
}

# module.naming.names.s3_bucket => "myapp-production-assets-us-east-1"
```

### Using the names map

```hcl
module "naming" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/_common/naming?ref=main"

  project_name = "myapp"
  environment  = "staging"
}

# Access any name from the map
# module.naming.names.vpc              => "myapp-staging-vpc"
# module.naming.names.alb              => "myapp-staging-alb"
# module.naming.names.rds_cluster      => "myapp-staging-aurora"
# module.naming.names.redis            => "myapp-staging-redis"
# module.naming.names.security_group   => "myapp-staging-sg"
# module.naming.names.log_group        => "/myapp-staging"
```

## Generated Names

| Key | Pattern | Example |
|-----|---------|---------|
| vpc | `{prefix}-vpc` | myapp-production-vpc |
| subnet_public | `{prefix}-public` | myapp-production-public |
| subnet_private | `{prefix}-private` | myapp-production-private |
| subnet_data | `{prefix}-data` | myapp-production-data |
| nat_gateway | `{prefix}-nat` | myapp-production-nat |
| internet_gateway | `{prefix}-igw` | myapp-production-igw |
| route_table | `{prefix}-rt` | myapp-production-rt |
| security_group | `{prefix}-sg` | myapp-production-sg |
| alb | `{prefix}-alb` | myapp-production-alb |
| target_group | `{prefix}-tg` | myapp-production-tg |
| asg | `{prefix}-asg` | myapp-production-asg |
| launch_template | `{prefix}-lt` | myapp-production-lt |
| rds_cluster | `{prefix}-aurora` | myapp-production-aurora |
| redis | `{prefix}-redis` | myapp-production-redis |
| s3_bucket | `{prefix}-{s3_suffix}` | myapp-production-assets |
| kms_key | `{prefix}-key` | myapp-production-key |
| secret | `{prefix}-secret` | myapp-production-secret |
| log_group | `/{prefix}` | /myapp-production |
| cloudfront | `{prefix}-cdn` | myapp-production-cdn |
| waf | `{prefix}-waf` | myapp-production-waf |
| backup_vault | `{prefix}-backup` | myapp-production-backup |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_name | Name of the project (lowercase, numbers, hyphens only) | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| s3_suffix | Suffix for S3 bucket names (must be globally unique) | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| prefix | Base prefix for resource names (`{project}-{environment}`) |
| names | Map of all standardized resource names |
| vpc_name | VPC name (convenience output) |
| alb_name | ALB name (convenience output) |
| rds_cluster_name | RDS cluster name (convenience output) |
| log_group_prefix | Log group prefix (convenience output) |
