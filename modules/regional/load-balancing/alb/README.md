# ALB Module

Creates an Application Load Balancer with HTTP and HTTPS listeners.

## Features

- Internet-facing or internal ALB
- HTTPS listener with ACM certificate
- HTTP to HTTPS redirect
- Access logs to S3
- Tier-based configuration
- Flexible default actions (fixed-response or forward)

## Usage

### Basic (HTTPS with redirect)

```hcl
module "alb" {
  source = "../../modules/regional/load-balancing/alb"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.id]

  certificate_arn = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
}
```

### With Target Group

```hcl
module "alb" {
  source = "../../modules/regional/load-balancing/alb"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.id]

  certificate_arn          = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
  default_action_type      = "forward"
  default_target_group_arn = module.target_group.arn
}
```

### Internal ALB

```hcl
module "internal_alb" {
  source = "../../modules/regional/load-balancing/alb"

  name        = "myapp-internal"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.internal_alb_sg.id]

  internal = true

  # Internal ALB might not need HTTPS
  enable_https = false
  enable_http  = true
  http_to_https_redirect = false
}
```

### With Access Logs (Enterprise)

```hcl
module "alb" {
  source = "../../modules/regional/load-balancing/alb"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.id]

  certificate_arn = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"

  # Access logs enabled by default in enterprise tier
  access_logs_bucket = "my-alb-logs-bucket"
  access_logs_prefix = "myapp/production"
}
```

### HTTP Only (Development)

```hcl
module "alb" {
  source = "../../modules/regional/load-balancing/alb"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.id]

  enable_https           = false
  http_to_https_redirect = false
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Idle Timeout | 60s | 60s | 120s |
| Deletion Protection | No | Yes | Yes |
| SSL Policy | TLS 1.3 | TLS 1.3 | TLS 1.3 |
| Access Logs | No | No | Yes |

## SSL Policies

The default SSL policy is `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09` which:
- Supports TLS 1.3 and TLS 1.2
- Disables older protocols (TLS 1.0, 1.1)
- Uses strong ciphers only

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
| security_group_ids | Security group IDs | `list(string)` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| internal | Internal ALB | `bool` | `false` | no |
| idle_timeout | Idle timeout seconds | `number` | tier default | no |
| enable_deletion_protection | Deletion protection | `bool` | tier default | no |
| enable_https | Enable HTTPS listener | `bool` | `true` | no |
| enable_http | Enable HTTP listener | `bool` | `true` | no |
| http_to_https_redirect | Redirect HTTP to HTTPS | `bool` | `true` | no |
| certificate_arn | ACM certificate ARN | `string` | `null` | no |
| ssl_policy | SSL policy | `string` | tier default | no |
| default_action_type | Default action (fixed-response/forward) | `string` | `"fixed-response"` | no |
| default_target_group_arn | Target group ARN for forward | `string` | `null` | no |
| enable_access_logs | Enable access logs | `bool` | tier default | no |
| access_logs_bucket | S3 bucket for logs | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ALB ID |
| arn | ALB ARN |
| arn_suffix | ALB ARN suffix (for CloudWatch) |
| name | ALB name |
| dns_name | ALB DNS name |
| zone_id | ALB Route53 zone ID |
| https_listener_arn | HTTPS listener ARN |
| http_listener_arn | HTTP listener ARN |
| config | Resolved configuration summary |

## Notes

### Access Logs S3 Bucket Policy

The S3 bucket for access logs needs a specific bucket policy. See [AWS documentation](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/enable-access-logging.html).

### Listener Rules

This module creates only default listeners. For path-based or host-based routing, create `aws_lb_listener_rule` resources separately referencing the listener ARNs from outputs.
