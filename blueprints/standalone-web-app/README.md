# Standalone Web App Blueprint

Complete single-account web application architecture that combines network, compute, data, and observability layers.

## What's Included

- **Network Stack** — VPC, NAT Gateway, Security Groups (ALB, App, Database, Cache)
- **Web Tier** — ALB, Target Group, Auto Scaling Group with EC2 instances
- **Data Tier** — RDS Aurora (PostgreSQL/MySQL), ElastiCache Redis, Secrets Manager
- **Observability** — CloudWatch Logs, Alarms (ALB, EC2, RDS, ElastiCache), Dashboard

## Usage

### Minimal (Starter)

```hcl
module "app" {
  source = "path/to/blueprints/standalone-web-app"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  create_cache = false
}
```

### Standard (Production-Ready)

```hcl
module "app" {
  source = "path/to/blueprints/standalone-web-app"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  certificate_arn     = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
  database_name       = "myapp_prod"
  alarm_sns_topic_arn = "arn:aws:sns:us-east-1:123456789:alerts"
}
```

### Enterprise (Full HA)

```hcl
module "app" {
  source = "path/to/blueprints/standalone-web-app"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  certificate_arn     = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
  database_name       = "myapp_prod"
  kms_key_arn         = "arn:aws:kms:us-east-1:123456789:key/abc-123"
  alarm_sns_topic_arn = "arn:aws:sns:us-east-1:123456789:alerts"
}
```

## Tier Comparison

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| AZs | 2 | 3 | 3 |
| NAT Strategy | Single | HA | Per-AZ |
| EC2 Min/Max | 1/2 | 2/6 | 3/10 |
| DB Mode | Serverless v2 | Serverless v2 | Provisioned |
| DB Instances | 1 | 2 | 3 |
| Cache Cluster Mode | No | No | Yes |
| Deletion Protection | No | No | Yes |

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              VPC (10.0.0.0/16)                              │
│                                                                             │
│  ┌─── Public Subnets ───────────────────────────────────────────────────┐  │
│  │  ALB (internet-facing)                                                │  │
│  │  NAT Gateway(s)                                                       │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌─── Private Subnets ──────────────────────────────────────────────────┐  │
│  │  Auto Scaling Group                                                   │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐                          │  │
│  │  │   EC2    │  │   EC2    │  │   EC2    │                          │  │
│  │  └──────────┘  └──────────┘  └──────────┘                          │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌─── Data Subnets ─────────────────────────────────────────────────────┐  │
│  │  RDS Aurora Cluster          ElastiCache Redis                        │  │
│  │  ┌─────────┐ ┌─────────┐   ┌─────────┐ ┌─────────┐                │  │
│  │  │ Writer  │ │ Reader  │   │ Primary │ │ Replica │                │  │
│  │  └─────────┘ └─────────┘   └─────────┘ └─────────┘                │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌─── Secrets Manager ──────────────────────────────────────────────────┐  │
│  │  • database-credentials                                               │  │
│  │  • cache-credentials                                                  │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌─── CloudWatch ───────────────────────────────────────────────────────┐  │
│  │  • Log Groups  • Alarms (ALB, EC2, RDS, Redis)  • Dashboard          │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| random | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| tier | Preset tier | `string` | `"standard"` | no |
| vpc_cidr | VPC CIDR block | `string` | `"10.0.0.0/16"` | no |
| availability_zones | AZ list | `list(string)` | `null` | no |
| nat_strategy | NAT strategy override | `string` | `null` | no |
| ami_id | AMI ID | `string` | `null` | no |
| instance_type | EC2 instance type | `string` | `null` | no |
| key_name | EC2 key pair | `string` | `null` | no |
| min_size | Minimum ASG size | `number` | `null` | no |
| max_size | Maximum ASG size | `number` | `null` | no |
| user_data | EC2 user data | `string` | `null` | no |
| certificate_arn | ACM certificate ARN | `string` | `null` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| target_port | Target port | `number` | `80` | no |
| create_database | Create RDS Aurora | `bool` | `true` | no |
| database_engine | Database engine | `string` | `"aurora-postgresql"` | no |
| database_name | Database name | `string` | `"app"` | no |
| create_cache | Create ElastiCache | `bool` | `true` | no |
| create_observability | Create CloudWatch | `bool` | `true` | no |
| alarm_sns_topic_arn | SNS topic for alarms | `string` | `null` | no |
| kms_key_arn | KMS key for encryption | `string` | `null` | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | VPC ID |
| alb_dns_name | ALB DNS name |
| http_url | HTTP URL |
| https_url | HTTPS URL |
| database_endpoint | Database writer endpoint |
| database_reader_endpoint | Database reader endpoint |
| database_secret_arn | Database credentials secret ARN |
| cache_endpoint | Cache primary endpoint |
| cache_secret_arn | Cache credentials secret ARN |
| security_group_ids | Map of all security group IDs |
| config | Resolved configuration summary |
