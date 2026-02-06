# AWS Terraform Library

Modular Infrastructure as Code library for AWS with a tier-based configuration system and support for standalone and multi-account deployments.

## Features

- **Tier System** — Starter (~$200/mo), Standard (~$650/mo), Enterprise (~$2000/mo) with full override capability
- **Three Abstraction Levels** — Modules (atomic) → Compositions (combined) → Blueprints (full architectures)
- **Account Modes** — Standalone (single account) or Multi-Account (AWS Organizations)
- **Multi-Region** — Cross-region replication and DNS failover for Enterprise tier
- **Security-First** — Encryption at rest/in transit, WAF, GuardDuty, CloudTrail, Security Hub, Config Rules, IMDSv2, S3 public access block
- **Container Ready** — ECR, ECS Fargate with autoscaling, VPC endpoints for private deployments
- **Serverless** — Lambda, API Gateway (HTTP API), DynamoDB with global tables
- **Enterprise Backup** — AWS Backup with cross-region and cross-account replication
- **Messaging** — SNS, SQS with DLQ, EventBridge for event-driven architectures

## Quick Start

### Standalone Web App (Starter)

```hcl
module "app" {
  source = "github.com/tcanani/aws-terraform-library//blueprints/standalone-web-app"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  create_cache = false  # No Redis for dev
}
```

### Standalone Web App (Standard)

```hcl
module "app" {
  source = "github.com/tcanani/aws-terraform-library//blueprints/standalone-web-app"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  certificate_arn     = "arn:aws:acm:us-east-1:123456789:certificate/abc-123"
  database_name       = "myapp_prod"
  alarm_sns_topic_arn = "arn:aws:sns:us-east-1:123456789:alerts"
}
```

### Multi-Account Foundation

```hcl
module "foundation" {
  source = "github.com/tcanani/aws-terraform-library//blueprints/multi-account-foundation"

  name        = "mycompany"
  environment = "production"
  tier        = "standard"

  security_account_alias = "mycompany-management"

  accounts = {
    security      = { email = "aws-security@mycompany.com", ou_name = "security" }
    shared        = { email = "aws-shared@mycompany.com",   ou_name = "shared" }
    workload-dev  = { email = "aws-dev@mycompany.com",      ou_name = "workloads" }
    workload-prod = { email = "aws-prod@mycompany.com",     ou_name = "workloads" }
  }
}
```

### Using Individual Modules

```hcl
module "vpc" {
  source = "github.com/tcanani/aws-terraform-library//modules/regional/networking/vpc"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}

module "database" {
  source = "github.com/tcanani/aws-terraform-library//modules/regional/data/rds-aurora"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]
  database_name      = "myapp"
}
```

## Tier Comparison

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| **Monthly Cost** | ~$200 | ~$650 | ~$2000 |
| **VPC AZs** | 2 | 3 | 3 |
| **NAT Gateway** | 1 (single) | 2 (HA) | 3 (per-AZ) |
| **EC2 ASG** | 1-2 (t3.micro) | 2-6 (t3.small) | 3-10 (t3.medium) |
| **RDS Aurora** | Serverless v2, 1 instance | Serverless v2, 2 instances | Provisioned, 3 instances |
| **ElastiCache Redis** | 1 node | Replication | Cluster mode |
| **WAF** | Disabled | Managed rules + rate limiting | Full + bot control |
| **CloudTrail** | Single-region, S3 only | Multi-region, CloudWatch, Insights | Multi-region, data events, Insights |
| **GuardDuty** | Basic | + S3 protection | + Malware, runtime, Lambda |
| **Password Policy** | 14 chars, no expiry | 14 chars, 90-day expiry | 16 chars, 60-day expiry |
| **ECS Fargate** | 1 task (256 CPU) | 2 tasks, autoscaling | 3 tasks, autoscaling |
| **Lambda** | 128 MB, 30s | 256 MB, X-Ray | 512 MB, VPC support |
| **Backup** | 7 days | 30 days | 90 days + cross-region |
| **Security Hub** | Best Practices | + CIS Benchmarks | + PCI DSS + aggregation |
| **Transit Gateway** | Single VPC | Multi-VPC | Cross-account (RAM) |
| **Deletion Protection** | No | No | Yes |
| **Multi-Region** | No | No | Yes (failover) |

All tier defaults can be overridden individually. Set `tier = null` for fully custom configuration.

## Architecture

```
aws-terraform-library/
│
├── modules/                          # 52 atomic modules
│   ├── _common/                      # Shared utilities
│   │   ├── naming/                   #   Resource naming conventions
│   │   └── tags/                     #   Standard tag generation
│   │
│   ├── global/                       # Account/global-scope resources
│   │   ├── account/
│   │   │   ├── organization/         #   AWS Organizations, OUs, SCPs
│   │   │   └── account-baseline/     #   IAM password policy, EBS encryption, IMDSv2
│   │   ├── cdn/
│   │   │   └── cloudfront-alb/       #   CloudFront distribution for ALB origin
│   │   ├── dns/
│   │   │   ├── route53-failover/     #   DNS failover with health checks
│   │   │   └── route53-zones/        #   Hosted zones (public/private) with query logging
│   │   └── iam/
│   │       ├── iam-role/             #   IAM roles with policy attachments
│   │       ├── iam-policy/           #   Reusable IAM policies
│   │       └── sso-permission-set/   #   AWS SSO permission sets with account assignments
│   │
│   ├── regional/                     # Region-scoped resources
│   │   ├── compute/
│   │   │   ├── ec2-asg/              #   Launch template + Auto Scaling Group
│   │   │   ├── ecr/                  #   ECR repositories with lifecycle policies
│   │   │   ├── ecs-cluster/          #   ECS clusters with capacity providers
│   │   │   ├── ecs-service/          #   ECS Fargate services with autoscaling
│   │   │   ├── lambda/               #   Lambda functions with execution roles
│   │   │   └── api-gateway/          #   HTTP API Gateway with routes/integrations
│   │   ├── data/
│   │   │   ├── rds-aurora/           #   Aurora PostgreSQL/MySQL (serverless or provisioned)
│   │   │   ├── rds-instance/         #   RDS instances with parameter groups
│   │   │   ├── elasticache-redis/    #   Redis with replication or cluster mode
│   │   │   └── dynamodb/             #   DynamoDB with autoscaling and global tables
│   │   ├── load-balancing/
│   │   │   ├── alb/                  #   Application Load Balancer
│   │   │   ├── target-group/         #   ALB target group with health checks
│   │   │   └── nlb/                  #   Network Load Balancer (TCP/UDP/TLS)
│   │   ├── messaging/
│   │   │   ├── sns-topic/            #   SNS topics with KMS encryption
│   │   │   ├── sqs-queue/            #   SQS queues with DLQ support
│   │   │   └── eventbridge/          #   EventBridge bus with rules and targets
│   │   ├── networking/
│   │   │   ├── vpc/                  #   VPC with public/private/data subnets
│   │   │   ├── nat/                  #   NAT Gateway (single, HA, or per-AZ)
│   │   │   ├── transit-gateway/      #   Transit Gateway with VPC attachments and RAM
│   │   │   └── vpc-endpoints/        #   Gateway and interface VPC endpoints
│   │   ├── observability/
│   │   │   ├── cloudwatch-logs/      #   Log groups with metric filters
│   │   │   ├── cloudwatch-alarms/    #   Pre-built alarms (ALB, EC2, RDS, Redis)
│   │   │   └── cloudwatch-dashboard/ #   Pre-built dashboard widgets
│   │   ├── secrets/
│   │   │   └── secrets-manager/      #   Secrets with rotation and replication
│   │   ├── security/
│   │   │   ├── kms/                  #   KMS keys with rotation
│   │   │   ├── security-group/       #   SGs with preset rules (ALB, app, DB, cache)
│   │   │   ├── acm/                  #   SSL certificates with DNS validation
│   │   │   ├── waf/                  #   WAFv2 with managed rules and rate limiting
│   │   │   ├── guardduty/            #   Threat detection with org delegation
│   │   │   ├── cloudtrail/           #   Audit logging with S3 and CloudWatch
│   │   │   ├── backup-vault/         #   AWS Backup vaults with vault lock
│   │   │   ├── backup-plan/          #   Backup plans with schedules and selections
│   │   │   ├── security-hub/         #   Security Hub with standards subscriptions
│   │   │   └── config-rules/         #   AWS Config recorder with managed rules
│   │   └── storage/
│   │       ├── s3-bucket/            #   S3 with versioning, encryption, lifecycle
│   │       └── efs/                  #   EFS file systems with mount targets
│   │
│   └── cross-region/                 # Multi-region replication
│       ├── rds-global-cluster/       #   Aurora Global Database
│       ├── elasticache-global-datastore/ # ElastiCache Global Datastore
│       ├── s3-replication/           #   S3 Cross-Region Replication
│       ├── secrets-replication/      #   Secrets Manager multi-region replication
│       ├── backup-cross-region/      #   Cross-region backup replication
│       └── backup-cross-account/     #   Cross-account backup sharing
│
├── compositions/                     # 8 module combinations
│   ├── network-stack/                #   VPC + NAT + Security Groups
│   ├── web-tier/                     #   ALB + Target Group + EC2 ASG
│   ├── data-tier/                    #   RDS Aurora + ElastiCache + Secrets Manager
│   ├── security-baseline/            #   Account Baseline + GuardDuty + CloudTrail + Security Hub + Config
│   ├── container-tier/               #   ECR + ECS Cluster + ECS Service + VPC Endpoints
│   ├── serverless-tier/              #   Lambda + API Gateway + DynamoDB
│   ├── backup-stack/                 #   Backup Vault + Plan + Cross-Region
│   └── messaging-stack/              #   SNS + SQS + EventBridge
│
├── blueprints/                       # 2 complete architectures
│   ├── standalone-web-app/           #   Network + Web + Data + Observability + Backup
│   └── multi-account-foundation/     #   Organizations + Security + SSO + Security Hub
│
├── presets/                          # 3 tier configurations
│   ├── starter.yaml
│   ├── standard.yaml
│   └── enterprise.yaml
│
├── examples/                         # Usage examples
└── docs/                             # Documentation
```

## Module Standards

Every module follows the same structure and conventions:

```
module-name/
├── versions.tf       # Terraform and provider constraints
├── variables.tf      # Inputs (name, environment, tier, tags + module-specific)
├── locals.tf         # Tier defaults resolution via coalesce()
├── main.tf           # Resource definitions
├── outputs.tf        # Outputs (id, arn, name, config + module-specific)
└── README.md         # Documentation with usage examples
```

**Tier resolution pattern** — each module resolves configuration through:
```hcl
# 1. Define tier defaults
tier_defaults = {
  starter    = { instance_count = 1, deletion_protection = false }
  standard   = { instance_count = 2, deletion_protection = false }
  enterprise = { instance_count = 3, deletion_protection = true }
}

# 2. Resolve: explicit variable > tier default
instance_count      = coalesce(var.instance_count, local.tier_config.instance_count)
deletion_protection = coalesce(var.deletion_protection, local.tier_config.deletion_protection)
```

## Requirements

| Name | Version |
|------|---------|
| Terraform | >= 1.14.0 |
| AWS Provider | >= 6.0, < 7.0 |
| Random Provider | >= 3.0 (compositions/blueprints) |

## Documentation

- [PRD](docs/prd.md) — Product requirements and technical decisions
- Each module, composition, and blueprint has its own README.md with usage examples

## License

Copyright 2026 Thiago Canani. All rights reserved.
