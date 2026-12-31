# NLB Module

Creates a Network Load Balancer with TCP/UDP/TLS listeners and target groups.

## Features

- Internet-facing or internal NLB
- Multiple listeners via `for_each`
- Multiple target groups via `for_each`
- TLS termination with ACM certificates
- Cross-zone load balancing
- Access logs to S3
- Health checks (TCP, HTTP, HTTPS)
- Source IP stickiness
- Tier-based configuration

## Usage

### Basic TCP Load Balancer

```hcl
module "nlb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/nlb?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.public_subnet_ids

  target_groups = {
    app = {
      port        = 80
      protocol    = "TCP"
      target_type = "ip"
    }
  }

  listeners = [
    {
      port             = 80
      protocol         = "TCP"
      target_group_key = "app"
    }
  ]
}
```

### TLS Termination

```hcl
module "nlb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/nlb?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.public_subnet_ids

  target_groups = {
    app = {
      port        = 80
      protocol    = "TCP"
      target_type = "ip"
      health_check = {
        protocol = "HTTP"
        path     = "/health"
      }
    }
  }

  listeners = [
    {
      port             = 443
      protocol         = "TLS"
      target_group_key = "app"
      certificate_arn  = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
    }
  ]
}
```

### Multiple Listeners and Target Groups

```hcl
module "nlb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/nlb?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.public_subnet_ids

  target_groups = {
    http = {
      port        = 80
      protocol    = "TCP"
      target_type = "ip"
    }
    grpc = {
      port        = 50051
      protocol    = "TCP"
      target_type = "ip"
      health_check = {
        protocol = "HTTP"
        path     = "/grpc.health.v1.Health/Check"
        port     = "8080"
      }
    }
  }

  listeners = [
    {
      port             = 80
      protocol         = "TCP"
      target_group_key = "http"
    },
    {
      port             = 50051
      protocol         = "TCP"
      target_group_key = "grpc"
    }
  ]
}
```

### Internal NLB with Access Logs (Enterprise)

```hcl
module "nlb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/nlb?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.private_subnet_ids
  internal   = true

  # Access logs enabled by default in enterprise tier
  access_logs_bucket = "my-nlb-logs-bucket"
  access_logs_prefix = "myapp/production"

  target_groups = {
    app = {
      port                 = 8080
      protocol             = "TCP"
      target_type          = "ip"
      deregistration_delay = 120
      stickiness = {
        enabled = true
        type    = "source_ip"
      }
    }
  }

  listeners = [
    {
      port             = 443
      protocol         = "TLS"
      target_group_key = "app"
      certificate_arn  = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
    }
  ]
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Cross-Zone Load Balancing | No | Yes | Yes |
| Deletion Protection | No | No | Yes |
| Access Logs | No | No | Yes |

## Notes

### NLB vs ALB

Use NLB when you need:
- Ultra-low latency (Layer 4)
- Static IP addresses or Elastic IPs
- TCP/UDP/TLS protocol support
- Millions of requests per second
- gRPC without HTTP/2 inspection

Use ALB when you need:
- Path-based or host-based routing (Layer 7)
- WebSocket support
- HTTP/2 inspection
- WAF integration

### Access Logs S3 Bucket Policy

The S3 bucket for access logs needs a specific bucket policy. See [AWS documentation](https://docs.aws.amazon.com/elasticloadbalancing/latest/network/load-balancer-access-logs.html).

### Target Registration

This module creates the NLB, listeners, and target groups. To register targets, use `aws_lb_target_group_attachment` resources or ECS/EKS service integrations referencing the target group ARNs from outputs.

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
| subnet_ids | List of subnet IDs for NLB (public subnets for internet-facing, private for internal) | `list(string)` | n/a | yes |
| vpc_id | VPC ID where NLB target groups will be created | `string` | n/a | yes |
| access_logs_bucket | S3 bucket name for access logs (required if access logs enabled) | `string` | `null` | no |
| access_logs_prefix | S3 prefix for access logs | `string` | `""` | no |
| enable_access_logs | Enable access logs (overrides tier default) | `bool` | `null` | no |
| enable_cross_zone_load_balancing | Enable cross-zone load balancing (overrides tier default) | `bool` | `null` | no |
| enable_deletion_protection | Enable deletion protection (overrides tier default) | `bool` | `null` | no |
| internal | Whether the NLB is internal (true) or internet-facing (false) | `bool` | `false` | no |
| ip_address_type | IP address type: ipv4 or dualstack | `string` | `"ipv4"` | no |
| listeners | List of listener configurations | <pre>list(object({<br/>    port             = number<br/>    protocol         = optional(string, "TCP")<br/>    target_group_key = string<br/>    ssl_policy       = optional(string, null)<br/>    certificate_arn  = optional(string, null)<br/>  }))</pre> | `[]` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_groups | Map of target group configurations | <pre>map(object({<br/>    port        = number<br/>    protocol    = optional(string, "TCP")<br/>    target_type = optional(string, "ip")<br/>    health_check = optional(object({<br/>      enabled             = optional(bool, true)<br/>      protocol            = optional(string, "TCP")<br/>      port                = optional(string, "traffic-port")<br/>      path                = optional(string, null)<br/>      healthy_threshold   = optional(number, 3)<br/>      unhealthy_threshold = optional(number, 3)<br/>      interval            = optional(number, 30)<br/>    }), {})<br/>    deregistration_delay = optional(number, 300)<br/>    stickiness = optional(object({<br/>      enabled = optional(bool, true)<br/>      type    = optional(string, "source_ip")<br/>    }), null)<br/>  }))</pre> | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | NLB ARN |
| arn_suffix | NLB ARN suffix (for CloudWatch metrics) |
| config | Resolved configuration for this NLB |
| dns_name | NLB DNS name |
| id | NLB ID |
| listener_arns | Map of listener keys to listener ARNs |
| name | NLB name |
| target_group_arn_suffixes | Map of target group keys to ARN suffixes (for CloudWatch metrics) |
| target_group_arns | Map of target group keys to target group ARNs |
| vpc_id | VPC ID (passthrough for target registration) |
| zone_id | NLB Route53 zone ID |
<!-- END_TF_DOCS -->
