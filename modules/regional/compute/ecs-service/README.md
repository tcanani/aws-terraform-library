# ECS Service Module

Creates a Fargate-based ECS service with task definition, IAM roles, CloudWatch logging, autoscaling, and optional load balancer integration.

## Features

- Fargate-compatible task definition
- Automatic IAM role creation (execution + task roles)
- CloudWatch Logs integration
- CPU and memory autoscaling
- Load balancer integration
- Deployment circuit breaker with rollback
- ECS Exec support for debugging
- Secrets Manager and SSM Parameter Store integration

## Usage

### Basic (with tier)

```hcl
module "ecs_service" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecs-service?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_id         = module.ecs_cluster.id
  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg.id]

  container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
  container_port  = 8080

  target_group_arn = module.target_group.arn
}
```

### With Environment Variables and Secrets

```hcl
module "ecs_service" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecs-service?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  cluster_id         = module.ecs_cluster.id
  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg.id]

  container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
  container_port  = 8080

  environment_variables = {
    APP_ENV  = "production"
    LOG_LEVEL = "info"
  }

  secrets = {
    DB_PASSWORD = "arn:aws:secretsmanager:us-east-1:123456789012:secret:myapp/db-password"
    API_KEY     = "arn:aws:ssm:us-east-1:123456789012:parameter/myapp/api-key"
  }
}
```

### Enterprise with ECS Exec

```hcl
module "ecs_service" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ecs-service?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  cluster_id         = module.ecs_cluster.id
  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.config.private_subnet_ids
  security_group_ids = [module.sg.id]

  container_image        = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
  container_port         = 8080
  enable_execute_command = true

  target_group_arn = module.target_group.arn
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| CPU | 256 | 512 | 1024 |
| Memory | 512 | 1024 | 2048 |
| Desired Count | 1 | 2 | 3 |
| Autoscaling | No | Yes (2-6) | Yes (3-10) |
| Circuit Breaker | No | Yes | Yes |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_id | ECS cluster ID to deploy the service into | `string` | n/a | yes |
| container_image | Container image URI (e.g., 123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest) | `string` | n/a | yes |
| container_port | Port the container listens on | `number` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| security_group_ids | List of security group IDs for the service | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs for the service (typically private subnets) | `list(string)` | n/a | yes |
| vpc_id | VPC ID for the service | `string` | n/a | yes |
| assign_public_ip | Assign public IP to tasks | `bool` | `false` | no |
| cpu | Task CPU units (overrides tier default) | `number` | `null` | no |
| desired_count | Desired number of tasks (overrides tier default) | `number` | `null` | no |
| enable_autoscaling | Enable application autoscaling (overrides tier default) | `bool` | `null` | no |
| enable_circuit_breaker | Enable deployment circuit breaker (overrides tier default) | `bool` | `null` | no |
| enable_execute_command | Enable ECS Exec for interactive debugging | `bool` | `false` | no |
| environment_variables | Environment variables for the container | `map(string)` | `{}` | no |
| health_check_grace_period | Health check grace period in seconds (when target group is attached) | `number` | `60` | no |
| max_count | Maximum number of tasks for autoscaling (overrides tier default) | `number` | `null` | no |
| memory | Task memory in MiB (overrides tier default) | `number` | `null` | no |
| min_count | Minimum number of tasks for autoscaling (overrides tier default) | `number` | `null` | no |
| secrets | Secrets for the container (map of name to Secrets Manager or SSM Parameter ARN) | `map(string)` | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_group_arn | Target group ARN for load balancer integration (optional) | `string` | `null` | no |
| task_execution_role_arn | Task execution role ARN (created automatically if null) | `string` | `null` | no |
| task_role_arn | Task role ARN (created automatically if null) | `string` | `null` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | ECS service ARN |
| config | Resolved configuration for this ECS service |
| id | ECS service ID |
| name | ECS service name |
<!-- END_TF_DOCS -->
