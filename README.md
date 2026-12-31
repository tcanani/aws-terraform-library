# AWS Terraform Library

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.14-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io)
[![AWS Provider](https://img.shields.io/badge/AWS_Provider-%3E%3D6.0-FF9900?logo=amazonaws&logoColor=white)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Modules](https://img.shields.io/badge/Modules-70-green)](modules/)

Modular Infrastructure as Code library for AWS with a tier-based configuration system and support for standalone and multi-account deployments.

> **Module sources:** everything can be used straight from this public repository, without an account or a token, as in the examples below. Replace `ref=main` with a commit hash to pin the version. The [examples](examples/) use relative paths: clone the repository and run them in place. The same modules are also published to an HCP Terraform private registry, for internal use.

## Features

- **Tier System** — Basic (~$35/mo), Starter (~$200/mo), Standard (~$650/mo), Enterprise (~$2000/mo) with full override capability
- **Three Abstraction Levels** — Modules (atomic) → Compositions (combined) → Blueprints (full architectures)
- **Account Modes** — Standalone (single account) or Multi-Account (AWS Organizations)
- **Multi-Region** — Cross-region replication and DNS failover for Enterprise tier
- **Security-First** — Encryption at rest/in transit, WAF, GuardDuty, CloudTrail, Security Hub, Config Rules, IMDSv2, S3 public access block
- **Container Ready** — ECR, ECS Fargate with autoscaling, VPC endpoints for private deployments
- **Serverless** — Lambda, API Gateway (HTTP API), DynamoDB with global tables
- **Edge Computing** — Lambda@Edge for CloudFront (security headers, URL rewriting, auth at edge)
- **AI/ML** — Cognito, OpenSearch Serverless, Bedrock Knowledge Base, Bedrock AgentCore (runtime, gateway, memory), SSM Parameter Store
- **Orchestration** — Step Functions (Standard/Express), EventBridge rules
- **Enterprise Backup** — AWS Backup with cross-region and cross-account replication
- **Messaging** — SNS, SQS with DLQ, EventBridge for event-driven architectures
- **CI/CD** — GitHub Actions pipelines for PR validation, formatting, and HCP registry publishing

## Quick Start

### Standalone Web App (Basic — ~$35/mo)

```hcl
module "app" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

  name        = "myblog"
  environment = "production"
  tier        = "basic"

  create_database    = false
  create_cache       = false
  user_data          = file("${path.module}/init.sh")
}
# Standalone EC2 + EIP, ALB, 2 AZs, no NAT, no ASG
```

### Standalone Web App (Starter)

```hcl
module "app" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  create_cache = false  # No Redis for dev
}
```

### Standalone Web App (Standard)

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

### Multi-Account Foundation

```hcl
module "foundation" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/multi-account-foundation?ref=main"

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
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}

module "database" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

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

| Feature | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| **Monthly Cost** | ~$35-45 | ~$200 | ~$650 | ~$2000 |
| **VPC AZs** | 2 | 2 | 3 | 3 |
| **NAT Gateway** | None | 1 (single) | 2 (HA) | 3 (per-AZ) |
| **Compute** | EC2 standalone + EIP | ASG 1-2 (t3.micro) | ASG 2-6 (t3.small) | ASG 3-10 (t3.medium) |
| **RDS Aurora** | Serverless 0.5 ACU | Serverless v2, 1 instance | Serverless v2, 2 instances | Provisioned, 3 instances |
| **ElastiCache Redis** | 1 node | 1 node | Replication | Cluster mode |
| **WAF** | Disabled | Disabled | Managed rules + rate limiting | Full + bot control |
| **CloudTrail** | Disabled | Single-region, S3 only | Multi-region, CloudWatch, Insights | Multi-region, data events, Insights |
| **GuardDuty** | Disabled | Basic | + S3 protection | + Malware, runtime, Lambda |
| **EKS** | Disabled | Public endpoint | Public + Private | Private only |
| **CI/CD** | Disabled | CodeBuild + Pipeline | + CodeDeploy B/G | + KMS + VPC builds |
| **Backup** | Disabled | 7 days | 30 days | 90 days + cross-region |
| **Security Hub** | Disabled | Best Practices | + CIS Benchmarks | + PCI DSS + aggregation |
| **Deletion Protection** | No | No | No | Yes |
| **Multi-Region** | No | No | No | Yes (failover) |

All tier defaults can be overridden individually. Set `tier = null` for fully custom configuration.

## Architecture

```
aws-terraform-library/
│
├── modules/                          # 70 atomic modules
│   ├── _common/                      # Shared utilities
│   │   ├── naming/                   #   Resource naming conventions
│   │   └── tags/                     #   Standard tag generation
│   │
│   ├── global/                       # Account/global-scope resources
│   │   ├── account/
│   │   │   ├── organization/         #   AWS Organizations, OUs, SCPs
│   │   │   └── account-baseline/     #   IAM password policy, EBS encryption, IMDSv2
│   │   ├── cdn/
│   │   │   ├── cloudfront-alb/       #   CloudFront distribution for ALB origin
│   │   │   └── lambda-at-edge/       #   Lambda@Edge for CloudFront customization
│   │   ├── dns/
│   │   │   ├── route53-failover/     #   DNS failover with health checks
│   │   │   └── route53-zones/        #   Hosted zones (public/private) with query logging
│   │   ├── iam/
│   │   │   ├── iam-role/             #   IAM roles with policy attachments
│   │   │   ├── iam-policy/           #   Reusable IAM policies
│   │   │   ├── sso-permission-set/   #   AWS SSO permission sets with account assignments
│   │   │   └── irsa/                 #   IAM Roles for Service Accounts (EKS)
│   │   └── state/
│   │       └── terraform-backend/    #   S3 + DynamoDB backend (bootstrap)
│   │
│   ├── regional/                     # Region-scoped resources
│   │   ├── ai/
│   │   │   ├── agentcore-gateway/    #   Bedrock AgentCore MCP gateway
│   │   │   └── agentcore-memory/     #   Bedrock AgentCore memory persistence
│   │   ├── compute/
│   │   │   ├── agentcore-runtime/    #   Bedrock AgentCore serverless runtime
│   │   │   ├── ec2-asg/              #   Launch template + Auto Scaling Group
│   │   │   ├── ec2-instance/         #   Standalone EC2 + EIP (basic tier)
│   │   │   ├── ecr/                  #   ECR repositories with lifecycle policies
│   │   │   ├── ecs-cluster/          #   ECS clusters with capacity providers
│   │   │   ├── ecs-service/          #   ECS Fargate services with autoscaling
│   │   │   ├── lambda/               #   Lambda functions with execution roles
│   │   │   ├── api-gateway/          #   HTTP API Gateway with routes/integrations
│   │   │   ├── step-functions/       #   Step Functions state machines
│   │   │   ├── eks-cluster/          #   EKS control plane with OIDC
│   │   │   ├── eks-node-group/       #   EKS managed node groups (EC2)
│   │   │   ├── eks-fargate-profile/  #   EKS Fargate profiles (serverless)
│   │   │   ├── eks-addons/           #   EKS addons (vpc-cni, coredns, ebs-csi)
│   │   │   └── eks-pod-identity/     #   IAM role for one ServiceAccount (EKS Pod Identity)
│   │   ├── data/
│   │   │   ├── rds-aurora/           #   Aurora PostgreSQL/MySQL (serverless or provisioned)
│   │   │   ├── rds-instance/         #   RDS instances with parameter groups
│   │   │   ├── elasticache-redis/    #   Redis with replication or cluster mode
│   │   │   ├── dynamodb/             #   DynamoDB with autoscaling and global tables
│   │   │   ├── opensearch-serverless/ #  OpenSearch Serverless collections (vector search)
│   │   │   └── bedrock-knowledge-base/ # Bedrock Knowledge Base with S3 + OpenSearch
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
│   │   │   ├── config-rules/         #   AWS Config recorder with managed rules
│   │   │   ├── ssm-parameter/       #   SSM Parameter Store for configuration
│   │   │   └── cognito/             #   Cognito User Pool + Identity Pool
│   │   ├── cicd/
│   │   │   ├── codebuild/            #   Build projects with VPC support
│   │   │   ├── codepipeline/         #   Multi-stage pipelines
│   │   │   └── codedeploy/           #   Blue/green and in-place deployments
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
├── compositions/                     # 12 module combinations
│   ├── network-stack/                #   VPC + NAT + Security Groups
│   ├── web-tier/                     #   ALB + Target Group + EC2 (basic) or ASG (starter+)
│   ├── data-tier/                    #   RDS Aurora + ElastiCache + Secrets Manager
│   ├── security-baseline/            #   Account Baseline + GuardDuty + CloudTrail + Security Hub + Config
│   ├── container-tier/               #   ECR + ECS Cluster + ECS Service + VPC Endpoints
│   ├── serverless-tier/              #   Lambda + API Gateway + DynamoDB
│   ├── backup-stack/                 #   Backup Vault + Plan + Cross-Region
│   ├── messaging-stack/              #   SNS + SQS + EventBridge
│   ├── kubernetes-tier/              #   EKS + Node Groups + Fargate + Addons + IRSA
│   ├── ci-cd-stack/                  #   CodeBuild + CodePipeline + CodeDeploy
│   ├── ai-agent-stack/              #   Cognito + Lambda + API GW + DynamoDB + S3 + CW
│   └── agentcore-stack/             #   AgentCore Runtime + Memory + Gateway
│
├── blueprints/                       # 2 complete architectures
│   ├── standalone-web-app/           #   Network + Web + Data + Observability + Backup
│   └── multi-account-foundation/     #   Organizations + Security + SSO + Security Hub
│
├── presets/                          # 4 tier configurations
│   ├── basic.yaml
│   ├── starter.yaml
│   ├── standard.yaml
│   └── enterprise.yaml
│
├── examples/                         # 30 usage examples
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
  basic      = { instance_count = 1, deletion_protection = false }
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

## Installation

### Option 1: Clone and use locally

```bash
git clone https://github.com/tcanani/aws-terraform-library.git
```

Reference modules via relative paths:

```hcl
module "vpc" {
  source = "../aws-terraform-library/modules/regional/networking/vpc"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Option 2: HCP Terraform Private Registry

For versioned module distribution, modules are published to the [HCP Terraform](https://app.terraform.io) private registry under the `canani` organization. Access needs a token of that organization; everyone else can use the GitHub source shown in the quick start.

```hcl
source  = "app.terraform.io/canani/<module-name>/aws"
version = "~> 1.0"
```

See [Getting Started](docs/getting-started.md) for full setup instructions.

## Documentation

- [Getting Started](docs/getting-started.md) — Setup, first deploy, and common patterns
- [Tier Comparison](docs/tier-comparison.md) — Detailed breakdown of what each tier provides
- [Architecture](docs/architecture.md) — Design principles, diagrams, and module organization
- [Business Examples](docs/business-examples.md) — Real-world infrastructure patterns by business type
- Each module, composition, and blueprint has its own README.md with usage examples

## License

This project is licensed under the Apache License 2.0 — see [LICENSE](LICENSE) for details.
