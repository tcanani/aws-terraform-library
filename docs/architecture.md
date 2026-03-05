# Architecture

## Design Principles

1. **Modular** -- Every AWS resource type is an independent module. Modules can be used alone or composed together. No hidden dependencies.

2. **Tier-based** -- Pre-configured defaults for three levels of robustness (Starter, Standard, Enterprise). No need to research and tune dozens of settings.

3. **Security-first** -- Encryption at rest and in transit by default. KMS, WAF, GuardDuty, CloudTrail, Security Hub, IMDSv2, S3 public access blocking, and VPC flow logs are built into every tier.

4. **Override-friendly** -- Every tier default can be overridden with an explicit variable. Set `tier = null` for fully custom configuration. No lock-in to any preset.

---

## Three Abstraction Levels

The library provides three levels of abstraction. Use the level that matches your needs.

```
+-----------------------------------------------------------------------+
|                          BLUEPRINTS                                   |
|                                                                       |
|   Complete architectures ready to deploy.                             |
|   Example: standalone-web-app, multi-account-foundation               |
|                                                                       |
|   +---------------------------------------------------------------+   |
|   |                      COMPOSITIONS                             |   |
|   |                                                               |   |
|   |   Pre-wired groups of related modules.                        |   |
|   |   Example: network-stack, web-tier, data-tier                 |   |
|   |                                                               |   |
|   |   +-------------------------------------------------------+   |   |
|   |   |                    MODULES                            |   |   |
|   |   |                                                       |   |   |
|   |   |   Atomic units. One resource type per module.         |   |   |
|   |   |   Example: vpc, alb, rds-aurora, security-group       |   |   |
|   |   +-------------------------------------------------------+   |   |
|   +---------------------------------------------------------------+   |
+-----------------------------------------------------------------------+
```

### Modules (68 total)

Atomic building blocks. Each module manages a single AWS resource type. Modules have no opinion about what else exists in your infrastructure -- they take inputs, create resources, and expose outputs.

```hcl
module "vpc" {
  source      = "...//modules/regional/networking/vpc"
  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Compositions (11 total)

Pre-wired combinations of modules that are commonly deployed together. Compositions handle the inter-module wiring (passing VPC IDs to security groups, subnet IDs to databases, etc.).

```hcl
module "network" {
  source      = "...//compositions/network-stack"
  name        = "myapp"
  environment = "production"
  tier        = "standard"
  # Internally creates: VPC + NAT + Security Groups
}
```

### Blueprints (2 total)

Complete architectures that wire together multiple compositions. Blueprints are the highest-level abstraction and are ready to deploy with minimal configuration.

```hcl
module "app" {
  source      = "...//blueprints/standalone-web-app"
  name        = "myapp"
  environment = "production"
  tier        = "standard"
  # Internally creates: Network Stack + Web Tier + Data Tier + Observability + Backup
}
```

---

## Module Organization

Modules are organized into three directories based on their scope:

```
modules/
├── _common/          # Shared utilities (naming, tags)
├── global/           # Account-level or global-scope resources
├── regional/         # Region-scoped resources
└── cross-region/     # Multi-region replication resources
```

### `_common/` -- Shared Utilities

Modules that other modules use internally for consistent naming and tagging. Not deployed directly.

- `naming` -- Resource naming conventions (`{name}-{environment}-{resource}`)
- `tags` -- Standard tag generation (Project, Environment, ManagedBy, Module, Tier)

### `global/` -- Account-Level Resources

Resources that are global in scope or operate at the account level. These are not tied to a specific region.

- `account/` -- AWS Organizations, account baseline (IAM password policy, EBS encryption, IMDSv2)
- `cdn/` -- CloudFront distributions, Lambda@Edge
- `dns/` -- Route53 hosted zones, failover routing
- `iam/` -- IAM roles, policies, SSO permission sets, IRSA
- `state/` -- Terraform backend (S3 + DynamoDB bootstrap)

### `regional/` -- Region-Scoped Resources

The majority of modules. Resources that exist within a single AWS region.

- `compute/` -- EC2 ASG, EC2 Instance, ECR, ECS Cluster, ECS Service, Lambda, API Gateway, EKS (cluster, node group, Fargate, addons)
- `data/` -- RDS Aurora, RDS Instance, ElastiCache Redis, DynamoDB, OpenSearch Serverless, Bedrock Knowledge Base
- `load-balancing/` -- ALB, NLB, Target Group
- `messaging/` -- SNS, SQS, EventBridge
- `networking/` -- VPC, NAT, Transit Gateway, VPC Endpoints
- `observability/` -- CloudWatch Logs, Alarms, Dashboard
- `secrets/` -- Secrets Manager
- `security/` -- KMS, Security Group, ACM, WAF, GuardDuty, CloudTrail, Backup Vault/Plan, Security Hub, Config Rules, SSM Parameter, Cognito
- `cicd/` -- CodeBuild, CodePipeline, CodeDeploy
- `storage/` -- S3 Bucket, EFS

### `cross-region/` -- Multi-Region Replication

Modules that set up replication between two or more regions. Used primarily by the Enterprise tier.

- `rds-global-cluster` -- Aurora Global Database
- `elasticache-global-datastore` -- ElastiCache Global Datastore
- `s3-replication` -- S3 Cross-Region Replication
- `secrets-replication` -- Secrets Manager multi-region replication
- `backup-cross-region` -- Cross-region backup copy
- `backup-cross-account` -- Cross-account backup sharing

---

## Tier System Architecture

The tier system is implemented entirely through Terraform `locals`. There are no separate code paths or conditional resources per tier -- just different default values.

### Resolution Flow

```
+-------------------+     +-------------------+     +-------------------+
|   User sets       |     |   Module          |     |   Final           |
|   tier="standard" | --> |   locals.tf       | --> |   Configuration   |
|   az_count=null   |     |   tier_defaults   |     |   az_count = 3    |
+-------------------+     +-------------------+     +-------------------+

+-------------------+     +-------------------+     +-------------------+
|   User sets       |     |   Module          |     |   Final           |
|   tier="starter"  | --> |   locals.tf       | --> |   Configuration   |
|   az_count=3      |     |   coalesce()      |     |   az_count = 3    |
+-------------------+     +-------------------+     +-------------------+
       ^                         ^                          ^
  Explicit var              Explicit wins              Override applied
  overrides tier            over tier default
```

### Implementation Pattern

Every module follows this exact pattern in `locals.tf`:

```hcl
locals {
  # Step 1: Define defaults for each tier
  tier_defaults = {
    starter    = { az_count = 2, enable_flow_logs = true, ... }
    standard   = { az_count = 3, enable_flow_logs = true, ... }
    enterprise = { az_count = 3, enable_flow_logs = true, ... }
  }

  # Step 2: Fallback defaults when tier is null
  defaults = { az_count = 2, enable_flow_logs = true, ... }

  # Step 3: Select the active tier config
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # Step 4: Resolve each setting (explicit > tier > default)
  az_count         = coalesce(var.az_count, local.tier_config.az_count)
  enable_flow_logs = coalesce(var.enable_flow_logs, local.tier_config.enable_flow_logs)
}
```

The preset YAML files (`presets/starter.yaml`, `presets/standard.yaml`, `presets/enterprise.yaml`) serve as the source of truth for tier values. Each module's `tier_defaults` map mirrors the relevant section of these YAML files.

---

## Standalone Architecture

The `standalone-web-app` blueprint deploys a complete web application stack in a single AWS account.

```
                            Internet
                               |
                         +-----+-----+
                         | CloudFront|
                         |   (CDN)   |
                         +-----+-----+
                               |
                         +-----+-----+
                         |    WAF    |  (Standard/Enterprise)
                         +-----+-----+
                               |
+------------------------------+-------------------------------+
|                         VPC (10.0.0.0/16)                    |
|                                                              |
|  +--Public Subnets---+  +--Public Subnets---+  +--Public--+  |
|  |   AZ-1            |  |   AZ-2            |  |   AZ-3   |  |
|  |                   |  |                   |  | (Std/Ent)|  |
|  |  +---+  +-----+   |  |  +---+  +-----+   |  |          |  |
|  |  |NAT|  | ALB |   |  |  |NAT|  | ALB |   |  |          |  |
|  |  +---+  +-----+   |  |  +---+  +-----+   |  |          |  |
|  +-------------------+  +-------------------+  +----------+  |
|                                                              |
|  +--Private Subnets--+  +--Private Subnets--+  +--Priv.---+  |
|  |   AZ-1            |  |   AZ-2            |  |   AZ-3   |  |
|  |                   |  |                   |  |          |  |
|  |  +-----+          |  |  +-----+          |  | +-----+  |  |
|  |  | EC2 |          |  |  | EC2 |          |  | | EC2 |  |  |
|  |  | ASG |          |  |  | ASG |          |  | | ASG |  |  |
|  |  +-----+          |  |  +-----+          |  | +-----+  |  |
|  +-------------------+  +-------------------+  +----------+  |
|                                                              |
|  +--Data Subnets-----+  +--Data Subnets-----+  +--Data----+  |
|  |   AZ-1            |  |   AZ-2            |  |   AZ-3   |  |
|  |                   |  |                   |  |          |  |
|  |  +-----+-----+    |  |  +-----+-----+    |  |          |  |
|  |  | RDS | Redis|   |  |  | RDS | Redis|   |  |          |  |
|  |  +-----+-----+    |  |  +-----+-----+    |  |          |  |
|  +-------------------+  +-------------------+  +----------+  |
|                                                              |
+--------------------------------------------------------------+
                               |
                +----+    +----+----+    +--------+
                | S3 |    | Secrets |    |  KMS   |
                +----+    +---------+    +--------+

    +---CloudWatch---+    +---SNS---+    +---Backup---+
    | Logs           |    | Alarms  |    | Vault      |
    | Alarms         |    |         |    | Plan       |
    | Dashboard      |    |         |    |            |
    +----------------+    +---------+    +------------+
```

**Components by composition:**

| Composition | Modules |
|-------------|---------|
| network-stack | VPC, NAT, Security Groups (ALB, app, database, cache) |
| web-tier | ALB, Target Group, EC2 ASG |
| data-tier | RDS Aurora, ElastiCache Redis, Secrets Manager |
| backup-stack | Backup Vault, Backup Plan, (optional) Cross-Region |
| (direct modules) | CloudWatch Logs, CloudWatch Alarms, CloudWatch Dashboard, SNS Topic |

---

## Multi-Account Architecture

The `multi-account-foundation` blueprint sets up an AWS Organizations structure with centralized security.

```
+--AWS Organizations (Management Account)----------------------------+
|                                                                    |
|  +--Organization--+   +--SSO-----------+   +--Security Hub------+ |
|  | Root           |   | Permission Sets|   | Finding Aggregator | |
|  |   +--security  |   | Admin          |   | Org Admin          | |
|  |   +--shared    |   | Developer      |   +-------------------+  |
|  |   +--workloads |   | ReadOnly       |                          |
|  |   (OUs)        |   +----------------+                          |
|  +-----------------+                                               |
|                                                                    |
|  +--Security Baseline (Management)----+                            |
|  | Account Baseline                   |                            |
|  |   IAM password policy              |                            |
|  |   EBS default encryption           |                            |
|  |   IMDSv2 enforcement               |                            |
|  | GuardDuty (org delegated admin)    |                            |
|  | CloudTrail (org trail)             |                            |
|  +------------------------------------+                            |
+--------------------------------------------------------------------+
         |                    |                    |
+--------+------+   +--------+------+   +---------+-----+
| Security      |   | Shared        |   | Workloads     |
| Account       |   | Account       |   | Account(s)    |
|               |   |               |   |               |
| GuardDuty     |   | Transit GW    |   | VPCs          |
| CloudTrail    |   | Shared VPC    |   | Applications  |
| Security Hub  |   | ECR Repos     |   | Databases     |
| Config Rules  |   | Logging S3    |   |               |
+---------------+   +---------------+   +---------------+
         |                    |                    |
         +--------------------+--------------------+
                              |
                     +--------+--------+
                     | Transit Gateway |
                     | (Enterprise)    |
                     +-----------------+
```

**Components:**

| Module/Composition | Purpose |
|-------------------|---------|
| organization | AWS Organizations with OUs, accounts, and SCPs |
| security-baseline | Account baseline + GuardDuty + CloudTrail |
| sso-permission-set | SSO permission sets with account assignments |
| security-hub | Finding aggregation across organization |

---

## Module Dependency Graph

The following shows data flow between modules. Arrows indicate outputs consumed as inputs.

### Standalone Web App Dependencies

```
                    vpc
                   / | \
                  /  |  \
                 v   v   v
               nat  sg   sg   sg   sg
               |   (alb) (app) (db) (cache)
               |    |     |     |     |
               |    v     v     |     |
               |   alb   ec2   |     |
               |    |    asg   |     |
               |    v     |    |     |
               |   target |    |     |
               |   group  |    |     |
               |    +--+--+    |     |
               |       |       |     |
               |       v       v     v
               |              rds   redis
               |               |     |
               |               v     v
               |           secrets-manager
               |
               v
         cloudwatch-logs
         cloudwatch-alarms
         cloudwatch-dashboard
```

### Key Dependencies

| Module | Depends On |
|--------|-----------|
| `nat` | `vpc` (subnet IDs) |
| `security-group` | `vpc` (VPC ID) |
| `alb` | `vpc` (subnet IDs), `security-group` (SG ID) |
| `target-group` | `vpc` (VPC ID) |
| `ec2-asg` | `vpc` (subnet IDs), `security-group` (SG ID), `target-group` (TG ARN) |
| `ecs-service` | `vpc` (subnet IDs), `security-group` (SG ID), `alb` / `target-group`, `ecs-cluster` |
| `rds-aurora` | `vpc` (subnet IDs), `security-group` (SG ID), `kms` (key ARN) |
| `elasticache-redis` | `vpc` (subnet IDs), `security-group` (SG ID), `kms` (key ARN) |
| `secrets-manager` | `kms` (key ARN) |
| `cloudwatch-alarms` | `alb` (ARN suffix), `ec2-asg` (ASG name), `rds-aurora` (cluster ID), `elasticache-redis` (replication group ID) |
| `cloudwatch-dashboard` | Same as cloudwatch-alarms |
| `waf` | `alb` (ALB ARN) |
| `cloudfront-alb` | `alb` (DNS name), `acm` (certificate ARN) |
| `backup-plan` | `backup-vault` (vault name) |
| `rds-global-cluster` | `rds-aurora` (cluster ARN) |
| `s3-replication` | `s3-bucket` (bucket ID, ARN) |
| `lambda` | `vpc` (optional, subnet IDs), `security-group` (optional, SG ID) |
| `api-gateway` | `lambda` (invoke ARN) |

---

## File Structure Convention

Every module follows a consistent 6-file structure:

```
module-name/
├── versions.tf       # Provider and Terraform version constraints
├── variables.tf      # Input variables
├── locals.tf         # Tier defaults and configuration resolution
├── main.tf           # Resource definitions
├── outputs.tf        # Output values
└── README.md         # Usage documentation and examples
```

### `versions.tf`

Declares required Terraform and provider versions. Identical across all modules:

```hcl
terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}
```

### `variables.tf`

Every module has four standard variables plus module-specific ones:

```hcl
variable "name"        { }  # Name prefix for all resources
variable "environment" { }  # dev / staging / production
variable "tier"        { }  # starter / standard / enterprise / null
variable "tags"        { }  # Additional tags (merged with defaults)
```

Module-specific variables default to `null` so the tier system can provide values.

### `locals.tf`

Contains the tier resolution logic. This is where the `tier_defaults` map and `coalesce()` calls live. Also contains naming logic, computed values, and default tags.

### `main.tf`

Resource definitions. References resolved values from `locals` rather than `var` directly for any tier-configurable setting.

### `outputs.tf`

Every module exposes at least three standard outputs:

```hcl
output "id"   { }  # Primary resource ID
output "arn"  { }  # Primary resource ARN
output "name" { }  # Resource name
```

Most modules also expose a `config` output with a summary of the resolved configuration:

```hcl
output "config" {
  value = {
    az_count         = local.az_count
    enable_flow_logs = local.enable_flow_logs
    # ...
  }
}
```

### `README.md`

Generated via `terraform-docs`. Contains module description, input/output tables, and usage examples.
