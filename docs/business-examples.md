# Business Examples

How real businesses map to infrastructure patterns using this library. Each example shows which modules, compositions, or blueprints to use, which tier fits, and estimated monthly cost.

## Quick Reference

| Business Model | Tier | Blueprint/Approach | Est. Cost |
|----------------|------|-------------------|-----------|
| Personal blog / portfolio | Free | standalone-web-app (minimal) | $15-30 |
| WordPress / content site | Starter | standalone-web-app | $150-250 |
| SaaS MVP (early stage) | Starter | standalone-web-app | $200-350 |
| SaaS production | Standard | standalone-web-app + backup | $600-900 |
| API-first SaaS | Standard | serverless-tier + data-tier | $300-800 |
| E-commerce | Standard | standalone-web-app + CDN | $700-1200 |
| Betting / high-traffic | Enterprise | Full blueprint + multi-region | $2000+ |
| Multi-account enterprise | Enterprise | multi-account-foundation | $2500+ |
| Serverless microservices | Starter-Standard | serverless-tier | $50-500 |
| Container workloads | Standard | container-tier + network-stack | $400-800 |

---

## 1. Personal Blog / Portfolio

**Who:** Developer with a personal site, static content, minimal traffic.

**Tier:** Basic

**What you deploy:**
```
standalone-web-app (tier = "basic")
  create_database    = false
  create_cache       = false
  create_observability = false
```

**Resources created (41):**
- VPC (2 AZs, public subnets, no NAT)
- ALB + 1x standalone EC2 (t3.micro) with EIP — no ASG
- Security groups (ALB + app)

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| ALB | ~$16 |
| t3.micro | $0 (free tier year 1) / ~$7.60 |
| EIP | ~$3.65 |
| VPC | $0 |
| **Total** | **~$20-27** |

**Example:** `examples/standalone-basic/`

**Upgrade path:** When traffic grows, change `tier = "starter"` to get NAT + auto-scaling (ASG replaces standalone EC2).

---

## 2. WordPress / Content Site

**Who:** Agency, freelancer, or business with a WordPress or CMS-based site. Needs a database and moderate availability.

**Tier:** Starter

**What you deploy:**
```
standalone-web-app (tier = "starter")
  create_cache = false    # Optional: enable for high-traffic sites
  database_engine = "aurora-mysql"  # WordPress uses MySQL
```

**Resources created (~45):**
- VPC (2 AZs, public + private subnets, single NAT)
- ALB + ASG (t3.micro, min=1, max=2)
- Aurora Serverless v2 (MySQL, 0.5-2 ACU)
- Secrets Manager (database credentials)
- Security groups (ALB, app, database)

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| ALB | ~$16 |
| t3.micro x1 | ~$7.60 |
| NAT Gateway | ~$32 |
| Aurora Serverless (0.5 ACU) | ~$44 |
| Secrets Manager | ~$0.40 |
| **Total** | **~$100-150** |

**Example:** `examples/standalone-starter/` (change `database_engine`)

---

## 3. SaaS MVP (Early Stage)

**Who:** Startup validating product-market fit. Needs a working app with database, can tolerate occasional downtime.

**Tier:** Starter

**What you deploy:**
```
standalone-web-app (tier = "starter")
  create_cache = false
  create_observability = true    # Monitor errors early
  create_alarm_sns_topic = true  # Get notified of issues
```

**Resources created (~55):**
- Everything from WordPress example, plus:
- CloudWatch Logs + Alarms + Dashboard
- SNS topic for alert notifications

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| Starter base | ~$100 |
| CloudWatch | ~$5-15 |
| SNS | ~$0.50 |
| **Total** | **~$120-170** |

**Example:** `examples/standalone-starter/` (enable observability)

**When to upgrade:** When you have paying customers and need Multi-AZ reliability.

---

## 4. SaaS Production

**Who:** SaaS with paying customers. Needs Multi-AZ, monitoring, backups, and HTTPS.

**Tier:** Standard

**What you deploy:**
```
standalone-web-app (tier = "standard")
  certificate_arn = "arn:aws:acm:..."  # HTTPS
  create_cache = true                   # Redis for sessions/caching
  create_observability = true
  create_alarm_sns_topic = true
  enable_backup = true
  backup_selections = [{
    name      = "database"
    resources = ["arn:aws:rds:..."]
  }]
```

**Resources created (~80+):**
- VPC (3 AZs, HA NAT)
- ALB (HTTPS) + ASG (t3.small, min=2, max=6)
- Aurora Serverless v2 (2 instances, Multi-AZ)
- ElastiCache Redis (cluster mode off)
- CloudWatch Logs + Alarms + Dashboard
- SNS topic for alerts
- Backup vault + daily backup plan
- Secrets Manager (DB + cache credentials)

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| ALB (HTTPS) | ~$20 |
| t3.small x2 | ~$30 |
| NAT HA (2 gateways) | ~$65 |
| Aurora (2 instances) | ~$90-180 |
| ElastiCache | ~$25 |
| Backup | ~$5-20 |
| CloudWatch | ~$15-30 |
| **Total** | **~$250-370** (data transfer extra) |

**Example:** `examples/standalone-standard/`

---

## 5. API-First SaaS (Serverless)

**Who:** API product with unpredictable traffic. Pay-per-request model is more cost-effective than always-on servers.

**Tier:** Standard (for production) or Starter (for MVP)

**What you deploy (compositions, not blueprint):**
```
# Network
network-stack (tier = "standard")

# API layer
serverless-tier
  lambda: handler + runtime
  api_gateway: HTTP API with routes
  dynamodb: PAY_PER_REQUEST

# Optional: add RDS if needed
data-tier (create_cache = false)
```

**Resources created:**
- VPC + NAT (if Lambda needs VPC access)
- API Gateway (HTTP API)
- Lambda function(s)
- DynamoDB table(s)
- CloudWatch Logs

**Cost breakdown (depends on traffic):**
| Resource | Monthly (1M requests) |
|----------|----------------------|
| API Gateway | ~$1 |
| Lambda (128MB, 200ms avg) | ~$0.40 |
| DynamoDB (1M reads + 250K writes) | ~$1.50 |
| NAT (if VPC) | ~$32 |
| **Total** | **~$3-35** (without NAT: ~$3) |

**Example:** `examples/lambda-api-gateway/` + `examples/dynamodb/`

**Key insight:** Serverless can be cheaper than Basic tier for low-traffic APIs. The cost scales with usage, not uptime.

---

## 6. E-Commerce

**Who:** Online store with product catalog, user accounts, payment processing.

**Tier:** Standard

**What you deploy:**
```
# Full web app
standalone-web-app (tier = "standard")
  certificate_arn = "..."
  create_cache = true    # Product catalog caching
  enable_backup = true   # Critical: order data

# Add CDN
cloudfront-alb
  alb_dns_name = module.webapp.alb_dns_name
  certificate_arn = "..."  # Must be in us-east-1

# Add WAF
waf (tier = "standard")
  resource_arn = module.cloudfront.arn
```

**Additional resources:**
- CloudFront distribution (global edge caching)
- WAF (SQL injection + rate limiting protection)

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| Standard base | ~$300 |
| CloudFront (100GB transfer) | ~$10 |
| WAF (standard rules) | ~$10-20 |
| **Total** | **~$320-400** |

---

## 7. High-Traffic Platform (Betting / Media / Gaming)

**Who:** Platform with strict latency requirements, high concurrency, regulatory compliance (e.g., a betting or media platform).

**Tier:** Enterprise

**What you deploy:**
```
# Primary region
standalone-web-app (tier = "enterprise")
  certificate_arn = "..."
  create_cache = true
  enable_backup = true

# Security baseline
security-baseline (tier = "enterprise")
  # GuardDuty + CloudTrail + Security Hub + Config Rules

# Multi-region (DR)
rds-global-cluster
elasticache-global-datastore
s3-replication
secrets-manager (replica_regions = [{ region = "eu-west-1" }])

# CDN + WAF
cloudfront-alb + waf (tier = "enterprise")

# DNS failover
route53-failover
  primary_region = "us-east-1"
  secondary_region = "eu-west-1"
```

**Resources created (200+):**
- Everything Standard, plus:
- Enterprise WAF (all rules, bot control, rate limiting)
- KMS (dedicated CMK per service)
- Full CloudTrail + GuardDuty + Security Hub + Config
- Multi-region database replication
- Route53 health checks + DNS failover
- Cross-region backups

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| Enterprise base | ~$800 |
| WAF (enterprise, bot control) | ~$50-100 |
| Multi-region replicas | ~$400-600 |
| Security suite | ~$50-100 |
| CloudFront (1TB) | ~$85 |
| Route53 failover | ~$5 |
| **Total** | **~$1400-2000+** |

---

## 8. Multi-Account Enterprise

**Who:** Company with separate AWS accounts for security, shared services, and workloads. Centralized governance.

**Tier:** Enterprise

**What you deploy:**
```
# Management account
multi-account-foundation (tier = "enterprise")
  organization_name = "mycompany"
  account_emails = {
    security = "security@mycompany.com"
    shared   = "shared@mycompany.com"
    workloads = "workloads@mycompany.com"
  }

# Each account gets:
security-baseline (tier = "enterprise")

# Cross-account networking
transit-gateway
  vpc_attachments = { ... }

# SSO
sso-permission-set
  managed_policies = ["arn:aws:iam::aws:policy/AdministratorAccess"]
```

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| AWS Organizations | $0 |
| Transit Gateway + attachments | ~$75-150 |
| GuardDuty (3 accounts) | ~$30-60 |
| CloudTrail (3 accounts) | ~$15-30 |
| Security Hub | ~$10-20 |
| Config Rules | ~$10-20 |
| SSO | $0 |
| **Total (governance only)** | **~$140-280** |

Add workload infrastructure per account on top.

**Example:** `examples/multi-account-standard/`

---

## 9. Container Workloads (ECS/Fargate)

**Who:** Team running containerized microservices. Docker-first workflow.

**Tier:** Standard

**What you deploy:**
```
# Network
network-stack (tier = "standard")

# Container infrastructure
container-tier (tier = "standard")
  container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
  create_ecr = true
  create_vpc_endpoints = true  # Required for Fargate in private subnets

# Optional: ALB in front
alb + target_group (wire to ECS service)
```

**Cost breakdown:**
| Resource | Monthly |
|----------|---------|
| Fargate (0.25 vCPU, 0.5GB x 2 tasks) | ~$18 |
| ALB | ~$20 |
| NAT (for ECR pull) | ~$32-65 |
| VPC Endpoints (alternative to NAT) | ~$15-20 |
| ECR | ~$1-5 |
| **Total** | **~$55-110** |

**Example:** `examples/container-tier/` or `examples/ecs-with-alb/`

**Tip:** VPC endpoints for ECR/CloudWatch/S3 can replace NAT Gateway and save ~$30/month.

---

## Decision Tree

```
What kind of project?
|
+-- Personal / learning / blog?
|   +-- Basic tier ($35-45/mo)
|
+-- Business with users?
|   |
|   +-- Still validating (MVP)?
|   |   +-- Starter tier ($150-250/mo)
|   |
|   +-- Paying customers?
|   |   |
|   |   +-- < 10K daily users?
|   |   |   +-- Standard tier ($400-800/mo)
|   |   |
|   |   +-- > 10K daily users or compliance needs?
|   |       +-- Enterprise tier ($1500+/mo)
|   |
|   +-- API-only / serverless?
|       +-- Serverless compositions ($3-100/mo)
|
+-- Enterprise / multi-account?
    +-- multi-account-foundation + Enterprise tier
```

## Tier Upgrade Path

```
Basic ──> Starter ──> Standard ──> Enterprise
$35        $200        $650         $2000+

Change one line:
  tier = "basic"
  tier = "starter"     # Adds: NAT, auto-scaling (ASG replaces standalone EC2)
  tier = "standard"    # Adds: Multi-AZ, HA NAT, larger instances, backups
  tier = "enterprise"  # Adds: KMS CMK, WAF, multi-region, full compliance
```

The key design principle: **upgrading is a one-line change**. All modules use the same `tier` variable, and the `coalesce()` pattern means any individual setting can be overridden independently of the tier.
