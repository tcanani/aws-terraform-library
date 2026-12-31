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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/alb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/alb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/alb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/alb?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/alb?ref=main"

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

## Notes

### Access Logs S3 Bucket Policy

The S3 bucket for access logs needs a specific bucket policy. See [AWS documentation](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/enable-access-logging.html).

### Listener Rules

This module creates only default listeners. For path-based or host-based routing, create `aws_lb_listener_rule` resources separately referencing the listener ARNs from outputs.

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
| security_group_ids | List of security group IDs for ALB | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs for ALB (must be public subnets for internet-facing) | `list(string)` | n/a | yes |
| vpc_id | VPC ID where ALB will be created | `string` | n/a | yes |
| access_logs_bucket | S3 bucket name for access logs (required if access logs enabled) | `string` | `null` | no |
| access_logs_prefix | S3 prefix for access logs | `string` | `null` | no |
| certificate_arn | ACM certificate ARN for HTTPS listener | `string` | `null` | no |
| default_action_type | Default action type for listeners: fixed-response or forward | `string` | `"fixed-response"` | no |
| default_target_group_arn | Default target group ARN (required if default_action_type is forward) | `string` | `null` | no |
| drop_invalid_header_fields | Drop invalid header fields | `bool` | `true` | no |
| enable_access_logs | Enable access logs (overrides tier default) | `bool` | `null` | no |
| enable_deletion_protection | Enable deletion protection (overrides tier default) | `bool` | `null` | no |
| enable_http | Enable HTTP listener | `bool` | `true` | no |
| enable_http2 | Enable HTTP/2 | `bool` | `true` | no |
| enable_https | Enable HTTPS listener | `bool` | `true` | no |
| fixed_response_content_type | Content type for fixed response | `string` | `"text/plain"` | no |
| fixed_response_message | Message body for fixed response | `string` | `"OK"` | no |
| fixed_response_status_code | Status code for fixed response | `string` | `"200"` | no |
| http_to_https_redirect | Redirect HTTP to HTTPS (requires both listeners enabled) | `bool` | `true` | no |
| idle_timeout | Idle timeout in seconds (overrides tier default) | `number` | `null` | no |
| internal | Whether the ALB is internal (true) or internet-facing (false) | `bool` | `false` | no |
| ip_address_type | IP address type: ipv4 or dualstack | `string` | `"ipv4"` | no |
| preserve_host_header | Preserve the Host header | `bool` | `false` | no |
| ssl_policy | SSL policy for HTTPS listener (overrides tier default) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | ALB ARN |
| arn_suffix | ALB ARN suffix (for CloudWatch metrics) |
| config | Resolved configuration for this ALB |
| dns_name | ALB DNS name |
| http_listener_arn | HTTP listener ARN |
| https_listener_arn | HTTPS listener ARN |
| id | ALB ID |
| listener_arns | Map of listener ARNs |
| name | ALB name |
| security_group_ids | Security group IDs (passthrough) |
| vpc_id | VPC ID (passthrough for target group creation) |
| zone_id | ALB Route53 zone ID |
<!-- END_TF_DOCS -->
