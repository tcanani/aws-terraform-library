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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/target-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/target-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/target-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/target-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/target-group?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/target-group?ref=main"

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
| vpc_id | VPC ID where target group will be created | `string` | n/a | yes |
| deregistration_delay | Deregistration delay in seconds (overrides tier default) | `number` | `null` | no |
| health_check_enabled | Enable health checks | `bool` | `true` | no |
| health_check_interval | Health check interval in seconds (overrides tier default) | `number` | `null` | no |
| health_check_matcher | HTTP codes to use when checking for a successful response | `string` | `"200-299"` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| health_check_port | Health check port (traffic-port uses target port) | `string` | `"traffic-port"` | no |
| health_check_protocol | Health check protocol | `string` | `null` | no |
| health_check_timeout | Health check timeout in seconds | `number` | `null` | no |
| healthy_threshold | Number of consecutive successful health checks | `number` | `null` | no |
| listener_arn | ALB listener ARN to attach this target group (optional) | `string` | `null` | no |
| listener_rule_conditions | Conditions for listener rule (path_pattern or host_header) | <pre>object({<br/>    path_patterns = optional(list(string), [])<br/>    host_headers  = optional(list(string), [])<br/>  })</pre> | `null` | no |
| listener_rule_priority | Priority for listener rule (1-50000) | `number` | `null` | no |
| load_balancing_algorithm | Load balancing algorithm: round_robin or least_outstanding_requests | `string` | `"round_robin"` | no |
| port | Port on which targets receive traffic | `number` | `80` | no |
| protocol | Protocol for routing traffic: HTTP or HTTPS | `string` | `"HTTP"` | no |
| protocol_version | Protocol version: HTTP1, HTTP2, or GRPC | `string` | `"HTTP1"` | no |
| slow_start | Slow start duration in seconds (0 to disable) | `number` | `0` | no |
| stickiness_cookie_name | Cookie name for app_cookie stickiness type | `string` | `null` | no |
| stickiness_duration | Stickiness duration in seconds | `number` | `86400` | no |
| stickiness_enabled | Enable sticky sessions | `bool` | `false` | no |
| stickiness_type | Stickiness type: lb_cookie or app_cookie | `string` | `"lb_cookie"` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_type | Type of target: instance, ip, lambda, or alb | `string` | `"instance"` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |
| unhealthy_threshold | Number of consecutive failed health checks | `number` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Target group ARN |
| arn_suffix | Target group ARN suffix (for CloudWatch metrics) |
| config | Resolved configuration for this target group |
| id | Target group ID |
| listener_rule_arn | Listener rule ARN (if created) |
| load_balancer_arns | List of ALB ARNs associated with this target group |
| name | Target group name |
| port | Target group port |
| protocol | Target group protocol |
| target_type | Target type |
| vpc_id | VPC ID |
<!-- END_TF_DOCS -->
