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
  source = "../../modules/regional/load-balancing/nlb"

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
  source = "../../modules/regional/load-balancing/nlb"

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
  source = "../../modules/regional/load-balancing/nlb"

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
  source = "../../modules/regional/load-balancing/nlb"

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

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| vpc_id | VPC ID | `string` | n/a | yes |
| subnet_ids | Subnet IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| internal | Internal NLB | `bool` | `false` | no |
| enable_cross_zone_load_balancing | Cross-zone LB | `bool` | tier default | no |
| enable_deletion_protection | Deletion protection | `bool` | tier default | no |
| ip_address_type | IP address type | `string` | `"ipv4"` | no |
| enable_access_logs | Enable access logs | `bool` | tier default | no |
| access_logs_bucket | S3 bucket for logs | `string` | `null` | no |
| access_logs_prefix | S3 prefix for logs | `string` | `""` | no |
| listeners | Listener configurations | `list(object)` | `[]` | no |
| target_groups | Target group configurations | `map(object)` | `{}` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | NLB ID |
| arn | NLB ARN |
| arn_suffix | NLB ARN suffix (for CloudWatch) |
| name | NLB name |
| dns_name | NLB DNS name |
| zone_id | NLB Route53 zone ID |
| listener_arns | Map of listener keys to ARNs |
| target_group_arns | Map of target group keys to ARNs |
| target_group_arn_suffixes | Map of target group keys to ARN suffixes |
| config | Resolved configuration summary |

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
