# ECS Cluster Module

Creates an ECS cluster with Fargate capacity providers, Container Insights, and optional execute command audit logging.

## Features

- Fargate and Fargate Spot capacity providers
- CloudWatch Container Insights
- Execute command audit logging (Enterprise)
- Configurable default capacity provider strategy

## Usage

### Basic (with tier)

```hcl
module "ecs_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecs-cluster?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with Execute Command Logging

```hcl
module "ecs_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecs-cluster?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"
}
```

### Custom with Fargate Spot Default

```hcl
module "ecs_cluster" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecs-cluster?ref=main"

  name        = "myapp"
  environment = "dev"

  container_insights        = true
  capacity_providers        = ["FARGATE", "FARGATE_SPOT"]
  default_capacity_provider = "FARGATE_SPOT"
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Container Insights | No | Yes | Yes |
| Capacity Providers | FARGATE | FARGATE, FARGATE_SPOT | FARGATE, FARGATE_SPOT |
| Execute Command Logging | No | No | Yes |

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
| capacity_providers | List of capacity providers (overrides tier default) | `list(string)` | `null` | no |
| container_insights | Enable CloudWatch Container Insights (overrides tier default) | `bool` | `null` | no |
| default_capacity_provider | Default capacity provider for the cluster | `string` | `"FARGATE"` | no |
| enable_execute_command_logging | Enable execute command audit logging (overrides tier default) | `bool` | `null` | no |
| log_group_name | CloudWatch log group name for execute command audit logs (auto-generated if not provided) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | ECS cluster ARN |
| config | Resolved configuration for this ECS cluster |
| id | ECS cluster ID |
| name | ECS cluster name |
<!-- END_TF_DOCS -->
