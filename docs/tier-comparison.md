# Tier Comparison

## Overview

The AWS Terraform Library uses a **tier system** to provide pre-configured defaults for every module. Instead of setting dozens of variables per module, you set `tier = "standard"` and get production-ready defaults instantly.

Three tiers are available:

| Tier | Description | Estimated Cost |
|------|-------------|---------------|
| **Starter** | Cost-optimized for MVPs, POCs, and development | ~$200/month |
| **Standard** | Balanced cost/performance for production workloads | ~$650/month |
| **Enterprise** | High-availability with multi-region disaster recovery | ~$2000/month |

Cost estimates are based on `us-east-1` pricing and assume typical usage patterns.

### How Tiers Work

Every module contains a `locals.tf` file with a `tier_defaults` map. When you set `tier = "standard"`, the module looks up the Standard configuration. When you set an explicit variable, it takes precedence over the tier default via `coalesce()`:

```hcl
locals {
  tier_defaults = {
    starter    = { instance_count = 1, deletion_protection = false }
    standard   = { instance_count = 2, deletion_protection = false }
    enterprise = { instance_count = 3, deletion_protection = true }
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # Explicit variable always wins
  instance_count      = coalesce(var.instance_count, local.tier_config.instance_count)
  deletion_protection = coalesce(var.deletion_protection, local.tier_config.deletion_protection)
}
```

Set `tier = null` to bypass all tier defaults and configure everything manually.

---

## Comparison Tables

### Networking

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| VPC Availability Zones | 2 | 3 | 3 |
| NAT Gateway Strategy | Single (1 NAT) | HA (2 NATs) | Per-AZ (3 NATs) |
| VPC Flow Logs | S3 only | S3 only | S3 + CloudWatch |
| Flow Logs Retention | 7 days | 30 days | 90 days |
| VPC Gateway Endpoints | s3 | s3, dynamodb | s3, dynamodb |
| VPC Interface Endpoints | None | ecr.api, ecr.dkr, ssm, secretsmanager, kms | ecr.api, ecr.dkr, ssm, secretsmanager, kms, logs, monitoring, sns, sqs, ecs, ecs-agent, ecs-telemetry |
| Transit Gateway | Disabled | Disabled | Enabled (cross-account via RAM) |
| Network Load Balancer | Disabled | Disabled | Cross-zone, deletion protection |

### Compute (EC2 ASG)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Instance Types | t3.small, t3.medium | t3.medium, t3.large | m5.large, m5.xlarge, c5.large |
| ASG Min / Max | 1 / 2 | 2 / 6 | 3 / 10 |
| Spot Instances | Disabled | Disabled | Enabled (capacity-optimized) |
| On-Demand Base Capacity | - | - | 2 |
| Detailed Monitoring | Disabled | Enabled | Enabled |
| Root Volume Size | 20 GB (gp3) | 30 GB (gp3) | 50 GB (gp3) |

### Containers (ECS Fargate)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| ECS Task CPU / Memory | 256 / 512 | 512 / 1024 | 1024 / 2048 |
| Desired Count | 1 | 2 | 3 |
| Autoscaling | Disabled | Enabled (2-6) | Enabled (3-10) |
| Circuit Breaker | Enabled | Enabled | Enabled |
| Capacity Providers | FARGATE | FARGATE, FARGATE_SPOT | FARGATE, FARGATE_SPOT |
| Container Insights | Disabled | Enabled | Enabled |
| Execute Command Logging | - | - | Enabled |
| ECR Tag Mutability | Mutable | Immutable | Immutable |
| ECR Encryption | AES256 | AES256 | KMS |
| ECR Max Images | 20 | 50 | 100 |
| ECR Scan on Push | Yes | Yes | Yes |

### Serverless (Lambda + API Gateway + DynamoDB)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Lambda Memory | 128 MB | 256 MB | 512 MB |
| Lambda Timeout | 30s | 60s | 120s |
| Lambda Tracing | PassThrough | PassThrough | Active (X-Ray) |
| Lambda Log Retention | 7 days | 30 days | 90 days |
| API Gateway Access Logs | Disabled | Enabled | Enabled |
| API Gateway Auto Deploy | Yes | Yes | No (manual) |
| API Gateway Burst Limit | 100 | 500 | 2000 |
| API Gateway Rate Limit | 50 | 200 | 1000 |
| DynamoDB Billing | Pay-per-request | Pay-per-request | Pay-per-request |
| DynamoDB PITR | Disabled | Enabled | Enabled |
| DynamoDB Global Tables | - | - | us-west-2 replica |

### Database (RDS Aurora)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Engine Mode | Serverless v2 | Serverless v2 | Provisioned |
| Instance Class | - (serverless) | - (serverless) | db.r5.large |
| Min / Max ACU (Serverless) | 0.5 / 2 | 0.5 / 8 | - |
| Instance Count | 1 | 2 (writer + reader) | 2 (writer + reader) |
| Multi-AZ | No | Yes | Yes |
| Backup Retention | 7 days | 30 days | 35 days (RDS maximum) |
| Deletion Protection | No | Yes | Yes |
| Performance Insights | No | Yes (7 days) | Yes (31 days) |
| Storage Encryption | Yes (KMS) | Yes (KMS) | Yes (KMS) |
| Global Database | No | No | Yes (cross-region) |

### Cache (ElastiCache Redis)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Node Type | cache.t3.micro | cache.t3.small | cache.r5.large |
| Node Count | 1 | 2 (replication) | Cluster mode (2 shards) |
| Replicas per Shard | - | - | 1 |
| Multi-AZ | No | Yes | Yes |
| Encryption at Rest | Yes | Yes | Yes |
| Encryption in Transit | Yes | Yes | Yes |
| Snapshot Retention | 1 day | 7 days | 14 days |
| Global Datastore | No | No | Yes (cross-region) |

### Load Balancing

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| ALB Idle Timeout | 60s | 60s | 120s |
| ALB Deletion Protection | No | Yes | Yes |
| ALB Access Logs | No | No | Yes |
| SSL Policy | TLS 1.3 | TLS 1.3 | TLS 1.3 |
| NLB | Disabled | Disabled | Cross-zone, deletion protection |

### Storage (S3)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Versioning | Yes | Yes | Yes |
| Encryption | KMS | KMS | KMS |
| Block Public Access | Yes | Yes | Yes |
| Lifecycle: to Standard-IA | 90 days | 60 days | 30 days |
| Lifecycle: to Glacier | - | 180 days | 90 days |
| Lifecycle: Expire Versions | - | - | 365 days |
| Cross-Region Replication | No | No | Yes |

### Storage (EFS)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Enabled | No | Yes | Yes |
| Performance Mode | - | General Purpose | General Purpose |
| Throughput Mode | - | Bursting | Elastic |
| Encryption | - | Yes | Yes |
| Backup | - | - | Yes |
| Lifecycle Policy | - | - | After 30 days |

### CDN (CloudFront)

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Price Class | PriceClass_100 (NA + EU) | PriceClass_200 (NA + EU + Asia) | PriceClass_All (Global) |
| HTTP Version | HTTP/2 + HTTP/3 | HTTP/2 + HTTP/3 | HTTP/2 + HTTP/3 |
| Min TLS Version | TLS 1.2 | TLS 1.2 | TLS 1.2 |
| Access Logging | No | No | Yes |
| Origin Failover | No | No | Yes |

### Security

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| **WAF** | Disabled | Enabled | Enabled |
| WAF Managed Rules | - | CommonRuleSet, KnownBadInputs | CommonRuleSet, KnownBadInputs, SQLi, Linux, BotControl |
| WAF Rate Limit | - | 2,000 req/5min | 5,000 req/5min |
| WAF Logging | - | No | Yes |
| **KMS** Key Rotation | Yes | Yes | Yes |
| KMS Deletion Window | 7 days | 14 days | 30 days |
| KMS Multi-Region | No | No | Yes |
| **GuardDuty** | Basic | Basic | + S3 protection |
| **Security Hub** | Disabled | AWS Best Practices | Best Practices + CIS Benchmarks |
| Security Hub Aggregator | - | - | Yes (org-wide) |
| Security Hub Org Admin | - | - | Yes |
| **Config Rules** | Disabled | Disabled | Enabled (org rules) |
| Config Delivery | - | - | Every 6 hours |
| **CloudTrail** | (via security-baseline) | (via security-baseline) | (via security-baseline) |

### Backup

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Retention | 7 days | 30 days | 90 days |
| Schedule | Daily at 5 AM UTC | Daily at 5 AM UTC | Every 4 hours |
| Continuous Backup (PITR) | No | No | Yes |
| Cross-Region Replication | No | No | Yes |
| Cross-Region Retention | - | - | 180 days |
| Cold Storage (Cross-Region) | - | - | - |
| Vault Lock | No | No | Yes (7-365 day retention) |
| Custom KMS Key | No | No | Yes |

### Messaging

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| **SNS** Encryption | No | Yes | Yes (custom KMS) |
| **SQS** Encryption | No | Yes | Yes (custom KMS) |
| SQS Message Retention | 4 days | 14 days | 14 days |
| SQS Visibility Timeout | 30s | 60s | 120s |
| SQS Dead Letter Queue | No | Yes (5 retries) | Yes (3 retries) |
| **EventBridge** Custom Bus | No | Yes | Yes (cross-account) |

### IAM

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| SSO Session Duration | 1 hour | 4 hours | 8 hours |

### Observability

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| CloudWatch Log Retention | 7 days | 30 days | 90 days |
| Container Insights | No | Yes | Yes |
| Alarm: CPU Threshold | 80% | 75% | 70% |
| Alarm: Memory Threshold | 80% | 75% | 70% |
| Alarm: Error Rate | 10% | 5% | 1% |
| Alarm: Latency (ms) | - | 1000 | 500 |
| Anomaly Detection | No | No | Yes |
| X-Ray Tracing | No | No | Yes (10% sampling) |
| Dashboards | Default | Default | Infrastructure + Application + Security |

### Multi-Region

| Feature | Starter | Standard | Enterprise |
|---------|---------|----------|------------|
| Enabled | No | No | Yes |
| Primary Region | - | - | us-east-1 |
| Secondary Region | - | - | us-west-2 |
| DNS Failover | - | - | Active/passive with health checks |
| Health Check Path | - | - | /health (30s interval) |
| RDS Global Database | - | - | Yes |
| ElastiCache Global Datastore | - | - | Yes |
| S3 Cross-Region Replication | - | - | Yes |
| Secrets Replication | - | - | Yes |
| Automatic Failover | - | - | Yes |

---

## Customization

### Override individual settings

Pick a tier for its defaults, then override specific values:

```hcl
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"

  # Override: use 3 AZs despite being on starter tier
  az_count = 3

  # Override: send flow logs to both S3 and CloudWatch
  flow_logs_destination = "both"
}
```

### Fully custom configuration

Set `tier = null` to disable all tier defaults. You are responsible for every setting:

```hcl
module "rds" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/rds-aurora?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = null  # No tier defaults

  # You must set everything explicitly
  engine_mode          = "provisioned"
  instance_class       = "db.r6g.xlarge"
  instance_count       = 3
  multi_az             = true
  backup_retention_period = 35
  deletion_protection  = true
  performance_insights_enabled = true

  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.db_sg.id]
  database_name      = "myapp"
}
```

### Mix tiers across modules

Different modules in the same project can use different tiers:

```hcl
# Production-grade networking
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"
  tier    = "enterprise"
  # ...
}

# Cost-optimized compute for staging
module "asg" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/ec2-asg?ref=main"
  tier    = "starter"
  # ...
}
```

---

## Choosing a Tier

### Use Starter when:

- Building an MVP or proof of concept
- Running development or staging environments
- Budget is the primary constraint
- Single-AZ availability is acceptable
- You do not need WAF, Security Hub, or compliance tooling

### Use Standard when:

- Running production workloads
- You need multi-AZ high availability
- WAF protection and monitoring are required
- Your application has moderate traffic and data volume
- You want a balance between cost and reliability

### Use Enterprise when:

- Running mission-critical applications
- Regulatory compliance is required (PCI DSS, CIS Benchmarks)
- You need multi-region disaster recovery
- Zero data loss and minimal downtime are requirements
- Your organization uses AWS Organizations with multiple accounts
- Full audit trail and security monitoring are mandatory

### Upgrade path

Tiers are designed for incremental upgrades. Start with Starter for development, move to Standard for production, and adopt Enterprise as your requirements grow. Since tiers are just variable defaults, upgrading is a single-line change:

```diff
- tier = "starter"
+ tier = "standard"
```

Run `terraform plan` after changing the tier to review all the changes before applying.
