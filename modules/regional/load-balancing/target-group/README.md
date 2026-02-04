# Target Group Module

Creates an ALB Target Group with health checks and optional listener rule.

## Features

- Multiple target types: instance, ip, lambda, alb
- Configurable health checks
- Sticky sessions (lb_cookie or app_cookie)
- Slow start for gradual traffic ramp-up
- Optional listener rule creation
- Tier-based defaults

## Usage

### Basic Instance Target Group

```hcl
module "tg" {
  source = "../../modules/regional/load-balancing/target-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  port     = 8080
  protocol = "HTTP"

  health_check_path = "/health"
}
```

### With Listener Rule (path-based routing)

```hcl
module "api_tg" {
  source = "../../modules/regional/load-balancing/target-group"

  name        = "myapp-api"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  port     = 8080
  protocol = "HTTP"

  health_check_path = "/api/health"

  # Attach to ALB listener with path-based routing
  listener_arn           = module.alb.https_listener_arn
  listener_rule_priority = 100

  listener_rule_conditions = {
    path_patterns = ["/api/*"]
  }
}
```

### With Host-based Routing

```hcl
module "api_tg" {
  source = "../../modules/regional/load-balancing/target-group"

  name        = "api"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  port     = 8080
  protocol = "HTTP"

  listener_arn           = module.alb.https_listener_arn
  listener_rule_priority = 100

  listener_rule_conditions = {
    host_headers = ["api.example.com"]
  }
}
```

### IP Target Type (for ECS/Fargate)

```hcl
module "ecs_tg" {
  source = "../../modules/regional/load-balancing/target-group"

  name        = "myapp-ecs"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"

  health_check_path = "/health"
}
```

### With Sticky Sessions

```hcl
module "tg" {
  source = "../../modules/regional/load-balancing/target-group"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  port     = 8080
  protocol = "HTTP"

  stickiness_enabled  = true
  stickiness_type     = "lb_cookie"
  stickiness_duration = 3600  # 1 hour
}
```

### gRPC Target Group

```hcl
module "grpc_tg" {
  source = "../../modules/regional/load-balancing/target-group"

  name        = "myapp-grpc"
  environment = "production"
  tier        = "standard"
  vpc_id      = module.vpc.id

  port             = 50051
  protocol         = "HTTP"
  protocol_version = "GRPC"

  health_check_path    = "/grpc.health.v1.Health/Check"
  health_check_matcher = "0-99"  # gRPC status codes
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Health Check Interval | 30s | 15s | 10s |
| Health Check Timeout | 10s | 5s | 5s |
| Healthy Threshold | 2 | 2 | 2 |
| Unhealthy Threshold | 3 | 2 | 2 |
| Deregistration Delay | 30s | 60s | 120s |

## Target Types

| Type | Use Case |
|------|----------|
| `instance` | EC2 instances (default) |
| `ip` | ECS tasks, containers, IPs |
| `lambda` | Lambda functions |
| `alb` | Another ALB (chaining) |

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
| port | Target port | `number` | `80` | no |
| protocol | Protocol (HTTP/HTTPS) | `string` | `"HTTP"` | no |
| target_type | Target type | `string` | `"instance"` | no |
| protocol_version | HTTP1/HTTP2/GRPC | `string` | `"HTTP1"` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| health_check_interval | Health check interval | `number` | tier default | no |
| healthy_threshold | Healthy threshold | `number` | tier default | no |
| unhealthy_threshold | Unhealthy threshold | `number` | tier default | no |
| deregistration_delay | Deregistration delay | `number` | tier default | no |
| slow_start | Slow start duration | `number` | `0` | no |
| stickiness_enabled | Enable sticky sessions | `bool` | `false` | no |
| stickiness_type | Stickiness type | `string` | `"lb_cookie"` | no |
| stickiness_duration | Cookie duration | `number` | `86400` | no |
| listener_arn | Listener ARN for rule | `string` | `null` | no |
| listener_rule_priority | Rule priority | `number` | `null` | no |
| listener_rule_conditions | Rule conditions | `object` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Target group ID |
| arn | Target group ARN |
| arn_suffix | ARN suffix (for CloudWatch) |
| name | Target group name |
| port | Target port |
| protocol | Target protocol |
| listener_rule_arn | Listener rule ARN (if created) |
| config | Resolved configuration |

## Notes

### Registering Targets

This module creates the target group but does NOT register targets. Use:

- **EC2/ASG**: Attach via `aws_autoscaling_attachment` or ASG's `target_group_arns`
- **ECS**: Configure in ECS service's `load_balancer` block
- **Lambda**: Use `aws_lambda_permission` and `aws_lb_target_group_attachment`
- **Manual**: Use `aws_lb_target_group_attachment` resource

### Health Check Matchers

- HTTP/HTTPS: `"200"` or `"200-299"` (status codes)
- gRPC: `"0-99"` (gRPC status codes)
