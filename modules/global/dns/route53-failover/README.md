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
  source = "path/to/modules/global/dns/route53-failover"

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
