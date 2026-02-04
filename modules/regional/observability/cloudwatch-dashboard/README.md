# CloudWatch Dashboard Module

Terraform module for creating Amazon CloudWatch Dashboards with pre-built widgets for ALB, EC2/ASG, RDS, and ElastiCache.

## Features

- **Pre-built Widgets**: Ready-to-use widgets for common AWS services
- **ALB Widgets**: Requests, response time, HTTP errors
- **EC2/ASG Widgets**: CPU, instance count, network
- **RDS Widgets**: CPU, connections, latency
- **ElastiCache Widgets**: CPU, memory, cache hits/misses
- **Custom Widgets**: Support for custom widget definitions

## Usage

### Full Stack Dashboard

```hcl
module "dashboard" {
  source = "path/to/modules/regional/observability/cloudwatch-dashboard"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  alb_config = {
    enabled            = true
    alb_arn_suffix     = module.alb.arn_suffix
    target_group_arn_suffix = module.target_group.arn_suffix
  }

  ec2_config = {
    enabled                = true
    autoscaling_group_name = module.asg.autoscaling_group_name
  }

  rds_config = {
    enabled               = true
    db_cluster_identifier = module.aurora.cluster_identifier
  }

  elasticache_config = {
    enabled              = true
    replication_group_id = module.redis.replication_group_id
  }
}

output "dashboard_url" {
  value = module.dashboard.url
}
```

### ALB Only

```hcl
module "dashboard" {
  source = "path/to/modules/regional/observability/cloudwatch-dashboard"

  name        = "myapp"
  environment = "production"

  alb_config = {
    enabled        = true
    alb_arn_suffix = module.alb.arn_suffix
  }
}
```

### With Custom Widgets

```hcl
module "dashboard" {
  source = "path/to/modules/regional/observability/cloudwatch-dashboard"

  name        = "myapp"
  environment = "production"

  alb_config = {
    enabled        = true
    alb_arn_suffix = module.alb.arn_suffix
  }

  custom_widgets = [
    {
      type   = "metric"
      x      = 0
      y      = 6
      width  = 12
      height = 6
      properties = {
        title  = "Lambda Invocations"
        region = "us-east-1"
        metrics = [
          ["AWS/Lambda", "Invocations", "FunctionName", "my-function", { stat = "Sum", period = 60 }]
        ]
        view = "timeSeries"
      }
    },
    {
      type   = "text"
      x      = 12
      y      = 6
      width  = 12
      height = 2
      properties = {
        markdown = "## Application Status\n\nMonitoring dashboard for production environment."
      }
    }
  ]
}
```

## Pre-built Widgets

### ALB Row (when enabled)

| Widget | Metrics | Width |
|--------|---------|-------|
| ALB Requests | RequestCount (Sum) | 8 |
| ALB Response Time | TargetResponseTime (Avg, p99) | 8 |
| ALB HTTP Errors | 4XX, 5XX counts | 8 |

### EC2/ASG Row (when enabled)

| Widget | Metrics | Width |
|--------|---------|-------|
| EC2 CPU Utilization | CPUUtilization (Avg) | 8 |
| ASG Instance Count | DesiredCapacity, InServiceInstances | 8 |
| EC2 Network | NetworkIn, NetworkOut | 8 |

### RDS Row (when enabled)

| Widget | Metrics | Width |
|--------|---------|-------|
| RDS CPU Utilization | CPUUtilization (Avg) | 8 |
| RDS Connections | DatabaseConnections | 8 |
| RDS Read/Write Latency | ReadLatency, WriteLatency | 8 |

### ElastiCache Row (when enabled)

| Widget | Metrics | Width |
|--------|---------|-------|
| Redis CPU Utilization | CPUUtilization (Avg) | 8 |
| Redis Memory | DatabaseMemoryUsagePercentage | 8 |
| Redis Cache Hits/Misses | CacheHits, CacheMisses | 8 |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| alb_config | ALB dashboard configuration | `object` | `{enabled=false}` | no |
| ec2_config | EC2/ASG dashboard configuration | `object` | `{enabled=false}` | no |
| rds_config | RDS dashboard configuration | `object` | `{enabled=false}` | no |
| elasticache_config | ElastiCache dashboard configuration | `object` | `{enabled=false}` | no |
| custom_widgets | Custom dashboard widgets | `list(object)` | `[]` | no |
| period_override | Default period override | `string` | `"auto"` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Dashboard name |
| arn | Dashboard ARN |
| name | Dashboard name |
| dashboard_name | Dashboard name (alias) |
| dashboard_arn | Dashboard ARN (alias) |
| url | Dashboard URL in AWS Console |
| config | Resolved configuration summary |

## Notes

- **Widget Layout**: Each row is 6 units high, total width is 24 units
- **Period Override**: Use "auto" for automatic period based on time range, or specify seconds
- **Custom Widgets**: Follow CloudWatch dashboard widget JSON format
- **ARN Suffix**: For ALB, use the portion after `loadbalancer/` in the ARN
