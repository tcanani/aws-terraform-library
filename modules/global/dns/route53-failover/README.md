# Route 53 Failover Module

Configures Route 53 DNS failover routing between primary and secondary regions with health checks and CloudWatch alarms.

## Features

- Hosted zone creation (or use existing)
- Failover routing policy with primary/secondary ALB targets
- Health checks with configurable interval and threshold
- CloudWatch alarm for primary health check status
- Additional failover records for multiple endpoints
- SNS notifications on health check failures

## Usage

```hcl
module "failover" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/global/dns/route53-failover?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  domain_name         = "example.com"
  primary_record_name = "app.example.com"

  primary_alb_dns_name   = module.primary_web.alb_dns_name
  primary_alb_zone_id    = module.primary_web.alb_zone_id
  secondary_alb_dns_name = module.secondary_web.alb_dns_name
  secondary_alb_zone_id  = module.secondary_web.alb_zone_id

  health_check_sns_topic_arn = module.alerts.topic_arn
}
```

## Tier Defaults

| Setting | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Health Check Interval | 30s | 30s | 10s |
| Failure Threshold | 3 | 3 | 2 |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| domain_name | Domain name for the hosted zone (e.g., example.com) | `string` | n/a | yes |
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| primary_alb_dns_name | Primary region ALB DNS name | `string` | n/a | yes |
| primary_alb_zone_id | Primary region ALB hosted zone ID | `string` | n/a | yes |
| primary_record_name | DNS record name for the primary endpoint (e.g., app.example.com) | `string` | n/a | yes |
| secondary_alb_dns_name | Secondary region ALB DNS name | `string` | n/a | yes |
| secondary_alb_zone_id | Secondary region ALB hosted zone ID | `string` | n/a | yes |
| additional_failover_records | Additional DNS records with failover routing | <pre>map(object({<br/>    record_name            = string<br/>    primary_alb_dns_name   = string<br/>    primary_alb_zone_id    = string<br/>    secondary_alb_dns_name = string<br/>    secondary_alb_zone_id  = string<br/>    health_check_path      = optional(string, "/health")<br/>  }))</pre> | `{}` | no |
| create_hosted_zone | Create a new Route 53 hosted zone | `bool` | `true` | no |
| enable_health_check_notification | Enable SNS notification for health check status changes | `bool` | `true` | no |
| health_check_failure_threshold | Number of consecutive failures before marking unhealthy | `number` | `null` | no |
| health_check_interval | Health check interval in seconds (10 or 30) | `number` | `null` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| health_check_port | Health check port | `number` | `443` | no |
| health_check_sns_topic_arn | SNS topic ARN for health check notifications | `string` | `null` | no |
| health_check_type | Health check type: HTTP, HTTPS, TCP | `string` | `"HTTPS"` | no |
| hosted_zone_id | Existing hosted zone ID (if create_hosted_zone is false) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Hosted zone ARN |
| config | Resolved configuration for this failover setup |
| id | Hosted zone ID |
| name | Domain name |
| name_servers | Name servers for the hosted zone |
| primary_health_check_id | Primary health check ID |
| primary_record_fqdn | Primary failover record FQDN |
| secondary_health_check_id | Secondary health check ID |
<!-- END_TF_DOCS -->
