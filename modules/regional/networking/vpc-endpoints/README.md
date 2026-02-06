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
  source = "../../modules/regional/networking/vpc-endpoints"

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
  source = "../../modules/regional/networking/vpc-endpoints"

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
  source = "../../modules/regional/networking/vpc-endpoints"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| subnet_ids | Subnet IDs for interface endpoints | `list(string)` | `[]` | no |
| gateway_endpoints | Gateway endpoint services | `list(string)` | tier default | no |
| interface_endpoints | Interface endpoint services | `list(string)` | tier default | no |
| private_dns_enabled | Enable private DNS | `bool` | `true` | no |
| route_table_ids | Route table IDs for gateway endpoints | `list(string)` | `[]` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Security group ID for interface endpoints |
| arn | Not applicable (empty string) |
| name | Name prefix used for endpoints |
| config | Resolved configuration (gateway_endpoint_ids, interface_endpoint_ids) |

## Notes

### Gateway vs Interface Endpoints

- **Gateway endpoints** (S3, DynamoDB) are free and route through route tables
- **Interface endpoints** use ENIs in your subnets and incur hourly + data charges

### Private DNS

When `private_dns_enabled = true` (default), AWS service DNS names resolve to the endpoint's private IP addresses within the VPC. This allows existing code to work without modification.
