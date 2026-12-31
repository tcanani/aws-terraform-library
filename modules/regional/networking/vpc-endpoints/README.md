# VPC Endpoints Module

Creates VPC gateway and interface endpoints for AWS services, reducing data transfer costs and improving security by keeping traffic within the AWS network.

## Features

- Gateway endpoints for S3 and DynamoDB
- Interface endpoints for ECR, ECS, CloudWatch Logs, Secrets Manager, SSM, KMS, STS, and more
- Automatic security group for interface endpoints
- Private DNS support
- Tier-based endpoint selection

## Usage

### Basic (with tier)

```hcl
module "vpc_endpoints" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc-endpoints?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id          = module.vpc.id
  subnet_ids      = module.vpc.config.private_subnet_ids
  route_table_ids = module.vpc.config.private_route_table_ids
}
```

### Enterprise (all endpoints)

```hcl
module "vpc_endpoints" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc-endpoints?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id          = module.vpc.id
  subnet_ids      = module.vpc.config.private_subnet_ids
  route_table_ids = module.vpc.config.private_route_table_ids
}
```

### Custom Endpoint Selection

```hcl
module "vpc_endpoints" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc-endpoints?ref=main"

  name        = "myapp"
  environment = "production"

  vpc_id          = module.vpc.id
  subnet_ids      = module.vpc.config.private_subnet_ids
  route_table_ids = module.vpc.config.private_route_table_ids

  gateway_endpoints   = ["s3"]
  interface_endpoints = ["ecr.api", "ecr.dkr", "logs"]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Gateway Endpoints | s3, dynamodb | s3, dynamodb | s3, dynamodb |
| Interface Endpoints | None | ecr.api, ecr.dkr, logs, secretsmanager, ssm | All (13 services) |

### Enterprise Interface Endpoints

ecr.api, ecr.dkr, ecs, ecs-agent, ecs-telemetry, logs, secretsmanager, ssm, ssmmessages, ec2messages, kms, sts, monitoring

## Notes

### Gateway vs Interface Endpoints

- **Gateway endpoints** (S3, DynamoDB) are free and route through route tables
- **Interface endpoints** use ENIs in your subnets and incur hourly + data charges

### Private DNS

When `private_dns_enabled = true` (default), AWS service DNS names resolve to the endpoint's private IP addresses within the VPC. This allows existing code to work without modification.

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
| vpc_id | VPC ID to create endpoints in | `string` | n/a | yes |
| gateway_endpoints | List of gateway endpoint service names to create (overrides tier default) | `list(string)` | `null` | no |
| interface_endpoints | List of interface endpoint service names to create (overrides tier default) | `list(string)` | `null` | no |
| private_dns_enabled | Enable private DNS for interface endpoints | `bool` | `true` | no |
| route_table_ids | List of route table IDs to associate with gateway endpoints | `list(string)` | `[]` | no |
| subnet_ids | List of subnet IDs for interface endpoints (typically private subnets) | `list(string)` | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Not applicable for VPC endpoints (multiple resources) |
| config | Resolved configuration for VPC endpoints |
| id | Security group ID for interface endpoints |
| name | Name prefix used for endpoints |
<!-- END_TF_DOCS -->
