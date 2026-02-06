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
  source = "../../modules/regional/compute/ecs-cluster"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Enterprise with Execute Command Logging

```hcl
module "ecs_cluster" {
  source = "../../modules/regional/compute/ecs-cluster"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"
}
```

### Custom with Fargate Spot Default

```hcl
module "ecs_cluster" {
  source = "../../modules/regional/compute/ecs-cluster"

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
| tier | Preset tier | `string` | `null` | no |
| container_insights | Enable Container Insights | `bool` | tier default | no |
| capacity_providers | Capacity provider list | `list(string)` | tier default | no |
| default_capacity_provider | Default capacity provider | `string` | `"FARGATE"` | no |
| enable_execute_command_logging | Enable exec command logging | `bool` | tier default | no |
| log_group_name | Log group for exec command audit | `string` | auto | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ECS cluster ID |
| arn | ECS cluster ARN |
| name | ECS cluster name |
| config | Resolved configuration (capacity_providers) |
