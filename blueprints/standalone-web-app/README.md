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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  create_cache = false
}
```

### Standard (Production-Ready)

```hcl
module "app" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |
| random | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| alarm_email | Email address for alarm notifications (creates SNS email subscription) | `string` | `null` | no |
| alarm_sns_topic_arn | SNS topic ARN for alarm notifications | `string` | `null` | no |
| ami_id | AMI ID for EC2 instances (if null, uses latest Amazon Linux 2023) | `string` | `null` | no |
| availability_zones | List of availability zones (if null, uses tier default count) | `list(string)` | `null` | no |
| backup_schedule | Backup schedule in AWS cron or rate expression | `string` | `null` | no |
| backup_selections | List of backup selections defining which resources to back up | <pre>list(object({<br/>    name      = string<br/>    resources = optional(list(string), [])<br/>    selection_tags = optional(list(object({<br/>      type  = string<br/>      key   = string<br/>      value = string<br/>    })), [])<br/>  }))</pre> | `[]` | no |
| certificate_arn | ACM certificate ARN for HTTPS | `string` | `null` | no |
| create_alarm_sns_topic | Create a dedicated SNS topic for alarm notifications | `bool` | `false` | no |
| create_cache | Create ElastiCache Redis | `bool` | `true` | no |
| create_database | Create RDS Aurora database | `bool` | `true` | no |
| create_observability | Create CloudWatch logs, alarms, and dashboard | `bool` | `true` | no |
| database_engine | Database engine: aurora-postgresql or aurora-mysql | `string` | `"aurora-postgresql"` | no |
| database_master_password | Database master password. It is kept in the Terraform state. When null, RDS manages it in Secrets Manager | `string` | `null` | no |
| database_master_username | Database master username | `string` | `"dbadmin"` | no |
| database_name | Database name | `string` | `"app"` | no |
| desired_capacity | Desired ASG capacity (overrides tier default) | `number` | `null` | no |
| enable_backup | Enable backup stack for database and other resources | `bool` | `false` | no |
| enable_flow_logs | Enable VPC flow logs | `bool` | `true` | no |
| health_check_path | Health check path | `string` | `"/health"` | no |
| iam_instance_profile | IAM instance profile name | `string` | `null` | no |
| instance_type | EC2 instance type (overrides tier default) | `string` | `null` | no |
| key_name | EC2 key pair name | `string` | `null` | no |
| kms_key_arn | KMS key ARN for encrypting all resources (database, cache, secrets) | `string` | `null` | no |
| max_size | Maximum ASG size (overrides tier default) | `number` | `null` | no |
| min_size | Minimum ASG size (overrides tier default) | `number` | `null` | no |
| nat_strategy | NAT strategy override: none, single, ha, per_az | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| target_port | Target port for application | `number` | `80` | no |
| tier | Preset tier (starter/standard/enterprise) or null for custom | `string` | `"standard"` | no |
| user_data | User data script for EC2 instances | `string` | `null` | no |
| vpc_cidr | VPC CIDR block | `string` | `"10.0.0.0/16"` | no |

## Outputs

| Name | Description |
|------|-------------|
| alarm_sns_topic_arn | SNS topic ARN for alarm notifications |
| alb_dns_name | ALB DNS name |
| alb_zone_id | ALB Route 53 zone ID (for DNS alias records) |
| asg_name | Auto Scaling Group name (null when using standalone EC2) |
| backup_plan_id | Backup plan ID |
| backup_vault_arn | Backup vault ARN |
| cache_endpoint | Cache primary endpoint |
| cache_port | Cache port |
| cache_secret_arn | Cache credentials secret ARN |
| config | Resolved configuration summary for this blueprint |
| data_subnet_ids | Data subnet IDs |
| database_endpoint | Database writer endpoint |
| database_master_user_secret_arn | ARN of the secret with the master username and password (null when database_master_password is set) |
| database_name | Database name |
| database_port | Database port |
| database_reader_endpoint | Database reader endpoint |
| database_secret_arn | ARN of the secret with the connection details. The password is in database_master_user_secret_arn, unless you set one |
| ec2_instance_id | EC2 instance ID (null when using ASG) |
| ec2_public_ip | EC2 public IP / EIP (null when using ASG) |
| http_url | HTTP URL |
| https_url | HTTPS URL (if certificate configured) |
| private_subnet_ids | Private subnet IDs |
| public_subnet_ids | Public subnet IDs |
| security_group_ids | Map of all security group IDs |
| vpc_id | VPC ID |
<!-- END_TF_DOCS -->
