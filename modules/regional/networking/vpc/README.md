# VPC Module

Creates a VPC with public, private, and data subnets across multiple availability zones.

## Features

- VPC with configurable CIDR block
- Public, private, and data subnets (one per AZ)
- Internet Gateway for public subnets
- Route tables per AZ (for NAT Gateway flexibility)
- VPC Flow Logs (S3 and/or CloudWatch)
- Restricted default security group
- Tier-based configuration (starter/standard/enterprise)

## Usage

### Basic (with tier)

```hcl
module "vpc" {
  source = "../../modules/regional/networking/vpc"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Custom configuration

```hcl
module "vpc" {
  source = "../../modules/regional/networking/vpc"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  # Override tier defaults
  az_count                 = 3
  enable_flow_logs         = true
  flow_logs_destination    = "both"
  flow_logs_retention_days = 90

  tags = {
    CostCenter = "engineering"
  }
}
```

### Full custom (no tier)

```hcl
module "vpc" {
  source = "../../modules/regional/networking/vpc"

  name        = "myapp"
  environment = "production"
  tier        = null

  cidr_block = "10.100.0.0/16"
  azs        = ["us-east-1a", "us-east-1b", "us-east-1c"]

  enable_flow_logs         = true
  flow_logs_destination    = "cloudwatch"
  flow_logs_retention_days = 30

  create_data_subnets = true

  tags = {
    CostCenter = "engineering"
  }
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| AZ Count | 2 | 3 | 3 |
| Flow Logs | S3 | S3 | S3 + CloudWatch |
| Flow Logs Retention | 7 days | 30 days | 90 days |

## Subnet Layout

With default CIDR `10.0.0.0/16`:

| Subnet Type | CIDR Range | Example (3 AZs) |
|-------------|------------|-----------------|
| Public | 10.0.0.0/20 - 10.0.80.0/20 | 10.0.0.0/20, 10.0.16.0/20, 10.0.32.0/20 |
| Private | 10.0.96.0/20 - 10.0.176.0/20 | 10.0.96.0/20, 10.0.112.0/20, 10.0.128.0/20 |
| Data | 10.0.192.0/20 - 10.0.272.0/20 | 10.0.192.0/20, 10.0.208.0/20, 10.0.224.0/20 |

## NAT Gateway

This module does NOT include NAT Gateways. Use the `nat` module to add NAT Gateway(s) to your private subnets:

```hcl
module "nat" {
  source = "../../modules/regional/networking/nat"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id            = module.vpc.id
  public_subnet_ids = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids
}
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
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| tier | Preset tier (starter/standard/enterprise) | `string` | `null` | no |
| cidr_block | CIDR block for the VPC | `string` | `"10.0.0.0/16"` | no |
| az_count | Number of AZs to use | `number` | tier default | no |
| azs | List of specific AZs | `list(string)` | auto | no |
| enable_flow_logs | Enable VPC Flow Logs | `bool` | tier default | no |
| flow_logs_destination | Flow logs destination (s3/cloudwatch/both) | `string` | tier default | no |
| flow_logs_retention_days | Flow logs retention in days | `number` | tier default | no |
| flow_logs_s3_bucket_arn | S3 bucket ARN for flow logs | `string` | `null` | no |
| create_data_subnets | Create data subnets | `bool` | `true` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | VPC ID |
| arn | VPC ARN |
| name | VPC Name |
| cidr_block | VPC CIDR block |
| azs | List of AZs used |
| public_subnet_ids | List of public subnet IDs |
| private_subnet_ids | List of private subnet IDs |
| data_subnet_ids | List of data subnet IDs |
| public_route_table_id | Public route table ID |
| private_route_table_ids | List of private route table IDs |
| private_route_table_ids_by_az | Map of AZ to private route table ID |
| internet_gateway_id | Internet Gateway ID |
| config | Resolved configuration summary |
