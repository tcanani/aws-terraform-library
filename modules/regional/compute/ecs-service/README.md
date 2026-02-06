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
  source = "../../modules/regional/compute/ecs-service"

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
  source = "../../modules/regional/compute/ecs-service"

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
  source = "../../modules/regional/compute/ecs-service"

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
| cluster_id | ECS cluster ID | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| subnet_ids | Subnet IDs | `list(string)` | n/a | yes |
| security_group_ids | Security group IDs | `list(string)` | n/a | yes |
| container_image | Container image URI | `string` | n/a | yes |
| container_port | Container port | `number` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| cpu | Task CPU units | `number` | tier default | no |
| memory | Task memory MiB | `number` | tier default | no |
| desired_count | Number of tasks | `number` | tier default | no |
| enable_autoscaling | Enable autoscaling | `bool` | tier default | no |
| min_count | Min tasks for autoscaling | `number` | tier default | no |
| max_count | Max tasks for autoscaling | `number` | tier default | no |
| target_group_arn | Target group ARN | `string` | `null` | no |
| assign_public_ip | Assign public IP | `bool` | `false` | no |
| enable_circuit_breaker | Enable circuit breaker | `bool` | tier default | no |
| health_check_grace_period | Health check grace period | `number` | `60` | no |
| task_execution_role_arn | Task execution role ARN | `string` | auto | no |
| task_role_arn | Task role ARN | `string` | auto | no |
| environment_variables | Container env vars | `map(string)` | `{}` | no |
| secrets | Container secrets (ARN refs) | `map(string)` | `{}` | no |
| enable_execute_command | Enable ECS Exec | `bool` | `false` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ECS service ID |
| arn | ECS service ARN |
| name | ECS service name |
| config | Resolved configuration (task_definition_arn, task_execution_role_arn, task_role_arn, log_group_name) |
