# Getting Started

This guide walks you through deploying your first infrastructure with the AWS Terraform Library. By the end, you will have a running VPC, load balancer, auto scaling group, and database -- all configured with security best practices.

## Prerequisites

| Requirement | Version | Notes |
|-------------|---------|-------|
| Terraform | >= 1.14.0 | [Install guide](https://developer.hashicorp.com/terraform/install) |
| AWS CLI | v2 | [Install guide](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) |
| AWS Account | - | With admin-level IAM credentials configured |

Verify your setup:

```bash
terraform version
# Terraform v1.14.x

aws sts get-caller-identity
# {
#   "Account": "123456789012",
#   "Arn": "arn:aws:iam::123456789012:user/youruser"
# }
```

## Installation

There is nothing to install: Terraform downloads the modules from this public repository, without an account or a token.

```hcl
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

The part after `//` is the folder of the module, composition or blueprint. Replace `ref=main` with a commit hash to pin the version, so that a later change here does not reach your infrastructure without your review.

## Your First Deploy

The fastest path is the **standalone-starter** example, which deploys a complete web application stack using the Starter tier (~$200/month).

### Step 1: Get the example

The examples refer to the modules by relative path, so run them inside the repository:

```bash
git clone https://github.com/tcanani/aws-terraform-library.git
cd aws-terraform-library/examples/standalone-starter
```

### Step 2: Review and configure variables

Open `main.tf` and adjust the variables to match your needs:

```hcl
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}
```

The blueprint is already configured with sensible defaults:

```hcl
module "webapp" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

  name        = var.name
  environment = var.environment
  tier        = "starter"

  # Disable cache to save costs in dev
  create_cache = false
}
```

### Step 3: Initialize Terraform

```bash
terraform init
```

This downloads the AWS provider and initializes all nested modules. You should see output confirming the provider installation and module initialization.

### Step 4: Preview the plan

```bash
terraform plan
```

Review the planned resources. For a Starter tier deployment with no cache, expect roughly 30-40 resources:

- VPC with 2 AZs, public/private/data subnets
- 1 NAT Gateway (single strategy)
- Security groups for ALB, app, and database
- Application Load Balancer with target group
- Auto Scaling Group with 1-2 instances (t3.small)
- RDS Aurora Serverless v2 (PostgreSQL)
- Secrets Manager secret for database credentials
- CloudWatch log group, alarms, and dashboard

### Step 5: Apply

```bash
terraform apply
```

Type `yes` when prompted. The deploy takes approximately 10-15 minutes (RDS cluster creation is the longest step).

### Step 6: Check outputs

```bash
terraform output
```

Key outputs:

```
alb_dns_name     = "myapp-dev-alb-123456789.us-east-1.elb.amazonaws.com"
database_endpoint = "myapp-dev-cluster.cluster-abc123.us-east-1.rds.amazonaws.com"
http_url         = "http://myapp-dev-alb-123456789.us-east-1.elb.amazonaws.com"
vpc_id           = "vpc-0abc123def456"
```

Open the `http_url` in a browser to verify the ALB is responding (it will return a 502 until you deploy application code to the instances).

### Tear Down

When you are done testing:

```bash
terraform destroy
```

## Understanding Tiers

Every module in this library supports a **tier** system that pre-configures resources based on your needs:

| Tier | Monthly Cost | Target Use Case |
|------|-------------|-----------------|
| **Starter** | ~$200 | MVPs, POCs, development environments |
| **Standard** | ~$650 | Production workloads with HA and monitoring |
| **Enterprise** | ~$2000 | Mission-critical with multi-region DR and compliance |

Set the tier at any level (module, composition, or blueprint):

```hcl
tier = "starter"    # Cost-optimized defaults
tier = "standard"   # Balanced production defaults
tier = "enterprise" # Maximum availability and security
tier = null         # No defaults -- you configure everything
```

For a detailed comparison of what each tier provides, see [Tier Comparison](tier-comparison.md).

## Common Patterns

### Override tier defaults

Tiers provide defaults, but every setting can be overridden. Set a variable explicitly and it takes precedence over the tier:

```hcl
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "starter"       # Start with starter defaults...

  az_count = 3                  # ...but use 3 AZs instead of 2
}
```

This works because of the `coalesce()` pattern in every module's `locals.tf`:

```hcl
az_count = coalesce(var.az_count, local.tier_config.az_count)
# If var.az_count is set, use it. Otherwise, use the tier default.
```

### Use modules individually

You do not need to use blueprints or compositions. Every module works standalone:

```hcl
module "vpc" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/networking/vpc?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}

module "alb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/load-balancing/alb?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_id    = module.vpc.id
  subnet_ids = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg.id]
}
```

### Use compositions for common groupings

Compositions combine related modules with pre-wired connections:

```hcl
# Instead of configuring VPC + NAT + Security Groups separately:
module "network" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//compositions/network-stack?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

Available compositions: `network-stack`, `web-tier`, `data-tier`, `security-baseline`, `container-tier`, `serverless-tier`, `backup-stack`, `messaging-stack`, `kubernetes-tier`, `ci-cd-stack`, `ai-agent-stack`.

### Use blueprints for complete architectures

Blueprints wire together multiple compositions into a full architecture:

```hcl
module "app" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"
}
```

### Skip optional components

Blueprints let you toggle components on or off:

```hcl
module "app" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//blueprints/standalone-web-app?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  create_cache        = false  # No Redis
  create_observability = false  # No CloudWatch
  enable_backup       = false  # No backup stack
}
```

## Next Steps

- **[Tier Comparison](tier-comparison.md)** -- Detailed breakdown of what each tier provides
- **[Architecture](architecture.md)** -- Design principles, diagrams, and module organization
- **Examples** -- Browse the `examples/` directory for 28 ready-to-use configurations:
  - `standalone-standard` -- Production standalone with Standard tier
  - `multi-account-standard` -- Multi-account with AWS Organizations
  - `container-tier` -- ECS Fargate deployment
  - `serverless-tier` -- Lambda + API Gateway + DynamoDB
  - `security-baseline` -- GuardDuty + CloudTrail + Security Hub + Config
  - `backup-stack` -- AWS Backup with cross-region replication
  - `messaging-stack` -- SNS + SQS + EventBridge
  - And more -- see `examples/` for the full list
