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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Custom configuration

```hcl
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/nat?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id            = module.vpc.id
  public_subnet_ids = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.private_route_table_ids
}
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
| az_count | Number of AZs to use (ignored if azs is provided) | `number` | `null` | no |
| azs | List of availability zones (overrides tier default if provided) | `list(string)` | `null` | no |
| cidr_block | CIDR block for the VPC | `string` | `"10.0.0.0/16"` | no |
| create_data_subnets | Whether to create data subnets (for RDS, ElastiCache) | `bool` | `true` | no |
| data_subnet_cidrs | List of CIDR blocks for data subnets (auto-calculated if null) | `list(string)` | `null` | no |
| data_subnet_suffix | Suffix to append to data subnet names | `string` | `"data"` | no |
| data_subnet_tags | Additional tags for data subnets | `map(string)` | `{}` | no |
| enable_dns_hostnames | Enable DNS hostnames in the VPC | `bool` | `true` | no |
| enable_dns_support | Enable DNS support in the VPC | `bool` | `true` | no |
| enable_flow_logs | Enable VPC Flow Logs (overrides tier default if provided) | `bool` | `null` | no |
| flow_logs_destination | Flow logs destination: s3, cloudwatch, or both | `string` | `null` | no |
| flow_logs_retention_days | Flow logs retention in days (for CloudWatch) | `number` | `null` | no |
| flow_logs_s3_bucket_arn | S3 bucket ARN for flow logs (required if destination includes s3) | `string` | `null` | no |
| flow_logs_traffic_type | Type of traffic to log: ACCEPT, REJECT, or ALL | `string` | `"ALL"` | no |
| instance_tenancy | Instance tenancy option (default/dedicated) | `string` | `"default"` | no |
| private_subnet_cidrs | List of CIDR blocks for private subnets (auto-calculated if null) | `list(string)` | `null` | no |
| private_subnet_suffix | Suffix to append to private subnet names | `string` | `"private"` | no |
| private_subnet_tags | Additional tags for private subnets | `map(string)` | `{}` | no |
| public_subnet_cidrs | List of CIDR blocks for public subnets (auto-calculated if null) | `list(string)` | `null` | no |
| public_subnet_suffix | Suffix to append to public subnet names | `string` | `"public"` | no |
| public_subnet_tags | Additional tags for public subnets | `map(string)` | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | VPC ARN |
| az_count | Number of availability zones |
| azs | List of availability zones used |
| cidr_block | VPC CIDR block |
| config | Resolved configuration for this VPC |
| data_route_table_ids | List of data route table IDs (one per AZ) |
| data_route_table_ids_by_az | Map of AZ to data route table ID |
| data_subnet_arns | List of data subnet ARNs |
| data_subnet_cidrs | List of data subnet CIDR blocks |
| data_subnet_ids | List of data subnet IDs |
| data_subnet_ids_by_az | Map of AZ to data subnet ID |
| default_network_acl_id | Default network ACL ID |
| default_security_group_id | Default security group ID (restricted) |
| flow_logs_cloudwatch_log_group_arn | CloudWatch Log Group ARN for flow logs |
| flow_logs_cloudwatch_log_group_name | CloudWatch Log Group name for flow logs |
| flow_logs_enabled | Whether VPC flow logs are enabled |
| flow_logs_iam_role_arn | IAM role ARN for flow logs |
| id | VPC ID |
| internet_gateway_arn | Internet Gateway ARN |
| internet_gateway_id | Internet Gateway ID |
| name | VPC Name |
| private_route_table_ids | List of private route table IDs (one per AZ) |
| private_route_table_ids_by_az | Map of AZ to private route table ID |
| private_subnet_arns | List of private subnet ARNs |
| private_subnet_cidrs | List of private subnet CIDR blocks |
| private_subnet_ids | List of private subnet IDs |
| private_subnet_ids_by_az | Map of AZ to private subnet ID |
| public_route_table_id | Public route table ID |
| public_subnet_arns | List of public subnet ARNs |
| public_subnet_cidrs | List of public subnet CIDR blocks |
| public_subnet_ids | List of public subnet IDs |
| public_subnet_ids_by_az | Map of AZ to public subnet ID |
<!-- END_TF_DOCS -->
