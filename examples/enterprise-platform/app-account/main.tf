# =============================================================================
# Enterprise Platform — Application Account
# =============================================================================
# The workload account where applications run. This is where the heavy
# infrastructure lives: EKS, databases, caches, queues, storage.
#
# Uses individual modules (not compositions/blueprints) for maximum control
# and customization — the enterprise platform pattern.
#
# DEPLOY ORDER: 3/3 — After master-account and shared-account.
#
# Cross-account dependencies (from shared-account outputs):
#   var.transit_gateway_id          — TGW for cross-account routing
#   var.backup_destination_vault_arn — Centralized backup vault
#   var.shared_backup_kms_key_arn   — KMS key for cross-account backup
#
# NOT IN LIBRARY (use native resources if needed):
#   - MSK (Managed Kafka)
#   - Client VPN
# =============================================================================

terraform {
  required_version = ">= 1.14.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# Variables
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Project name"
  type        = string
  default     = "enterprise"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "domain_name" {
  description = "Primary domain name"
  type        = string
  default     = "example.com"
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = ""
}

# Cross-account variables (from shared-account outputs)
variable "transit_gateway_id" {
  description = "Transit Gateway ID from shared-account"
  type        = string
}

variable "backup_destination_vault_arn" {
  description = "Centralized backup vault ARN from shared-account"
  type        = string
}

variable "shared_backup_kms_key_arn" {
  description = "Backup KMS key ARN from shared-account"
  type        = string
}

# -----------------------------------------------------------------------------
# Locals
# -----------------------------------------------------------------------------

locals {
  tier = "enterprise"

  tags = {
    Project     = var.name
    Environment = var.environment
    Account     = "app"
    Example     = "enterprise-platform"
    Backup      = "true"
  }

  # Database definitions — add more entries to scale (enterprise setups commonly have 5-20)
  databases = {
    core = {
      database_name  = "core"
      instance_count = 2
    }
    auth = {
      database_name  = "auth"
      instance_count = 2
    }
    audit = {
      database_name  = "audit"
      instance_count = 1
    }
  }

  # SQS queue definitions — add more entries to scale (enterprise setups commonly have 10-30)
  sqs_standard_queues = ["notification-send", "webhook-events", "audit-logs"]
  sqs_fifo_queues     = ["order-processing", "email-delivery"]
}

# =============================================================================
# 1. NETWORK FOUNDATION
# =============================================================================

module "vpc" {
  source = "../../../modules/regional/networking/vpc"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  cidr_block       = "10.21.0.0/16"
  az_count         = 3
  enable_flow_logs = true

  tags = local.tags
}

module "nat" {
  source = "../../../modules/regional/networking/nat"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  public_subnet_ids       = module.vpc.public_subnet_ids
  private_route_table_ids = module.vpc.config.private_route_table_ids
  data_route_table_ids    = module.vpc.config.data_route_table_ids

  tags = local.tags
}

# Attach app VPC to shared Transit Gateway (cross-account via RAM)
# The TGW is created in shared-account and RAM-shared to this account.
# Use native resource since the module always creates a new TGW.
resource "aws_ec2_transit_gateway_vpc_attachment" "app" {
  transit_gateway_id = var.transit_gateway_id
  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids

  transit_gateway_default_route_table_association = true
  transit_gateway_default_route_table_propagation = true

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}-tgw-attachment"
  })
}

module "vpc_endpoints" {
  source = "../../../modules/regional/networking/vpc-endpoints"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  vpc_id     = module.vpc.id
  subnet_ids = module.vpc.private_subnet_ids

  tags = local.tags
}

# Security Groups
module "sg_eks" {
  source = "../../../modules/regional/security/security-group"

  name        = "${var.name}-eks"
  environment = var.environment
  tier        = local.tier
  vpc_id      = module.vpc.id
  type        = "app"
  app_port    = 443

  tags = local.tags
}

module "sg_database" {
  source = "../../../modules/regional/security/security-group"

  name        = "${var.name}-db"
  environment = var.environment
  tier        = local.tier
  vpc_id      = module.vpc.id
  type        = "database"

  source_security_group_ids = [module.sg_eks.id]

  tags = local.tags
}

module "sg_redis" {
  source = "../../../modules/regional/security/security-group"

  name        = "${var.name}-redis"
  environment = var.environment
  tier        = local.tier
  vpc_id      = module.vpc.id
  type        = "cache"

  source_security_group_ids = [module.sg_eks.id]

  tags = local.tags
}

# =============================================================================
# 2. SECURITY & ENCRYPTION
# =============================================================================

module "account_baseline" {
  source = "../../../modules/global/account/account-baseline"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  account_alias = "${var.name}-app"

  tags = local.tags
}

module "kms_rds" {
  source = "../../../modules/regional/security/kms"

  name        = "${var.name}-rds"
  environment = var.environment
  tier        = local.tier
  description = "KMS key for RDS Aurora encryption"

  tags = local.tags
}

module "kms_general" {
  source = "../../../modules/regional/security/kms"

  name        = "${var.name}-general"
  environment = var.environment
  tier        = local.tier
  description = "KMS key for S3, EKS secrets, and general encryption"

  tags = local.tags
}

# Secrets Manager — one per database (for_each pattern)
module "db_secrets" {
  source = "../../../modules/regional/secrets/secrets-manager"

  for_each = local.databases

  name        = "${var.name}-${each.key}"
  environment = var.environment
  tier        = local.tier
  kms_key_id  = module.kms_rds.id

  tags = local.tags
}

# =============================================================================
# 3. COMPUTE — EKS Kubernetes
# =============================================================================

module "ecr" {
  source = "../../../modules/regional/compute/ecr"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  image_tag_mutability = "IMMUTABLE"
  scan_on_push         = true
  encryption_type      = "KMS"
  kms_key_arn          = module.kms_general.arn

  tags = local.tags
}

module "eks_cluster" {
  source = "../../../modules/regional/compute/eks-cluster"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  subnet_ids                = module.vpc.private_subnet_ids
  security_group_ids        = [module.sg_eks.id]
  endpoint_public_access    = false
  enable_oidc               = true
  enable_secrets_encryption = true
  kms_key_arn               = module.kms_general.arn

  tags = local.tags
}

module "eks_node_group" {
  source = "../../../modules/regional/compute/eks-node-group"

  name         = var.name
  environment  = var.environment
  tier         = local.tier
  cluster_name = module.eks_cluster.name
  subnet_ids   = module.vpc.private_subnet_ids

  instance_types = ["t3.xlarge"]
  desired_size   = 5
  min_size       = 3
  max_size       = 15
  disk_size      = 100
  capacity_type  = "ON_DEMAND"

  tags = local.tags
}

module "eks_addons" {
  source = "../../../modules/regional/compute/eks-addons"

  name         = var.name
  environment  = var.environment
  tier         = local.tier
  cluster_name = module.eks_cluster.name

  tags = local.tags
}

# IRSA — IAM role for Kubernetes service accounts
module "irsa_app" {
  source = "../../../modules/global/iam/irsa"

  name                 = "${var.name}-app"
  environment          = var.environment
  tier                 = local.tier
  oidc_provider_arn    = module.eks_cluster.config.oidc_provider_arn
  oidc_provider_url    = module.eks_cluster.config.oidc_provider_url
  service_account_name = "app-service-account"

  inline_policies = {
    app = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid    = "Queues"
          Effect = "Allow"
          Action = [
            "sqs:SendMessage",
            "sqs:ReceiveMessage",
            "sqs:DeleteMessage",
            "sqs:ChangeMessageVisibility",
            "sqs:GetQueueAttributes",
            "sqs:GetQueueUrl"
          ]
          Resource = concat(values(module.sqs_standard)[*].arn, values(module.sqs_fifo)[*].arn)
        },
        {
          Sid      = "DatabaseSecrets"
          Effect   = "Allow"
          Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
          Resource = values(module.db_secrets)[*].arn
        },
        {
          Sid      = "DatabaseSecretsKey"
          Effect   = "Allow"
          Action   = ["kms:Decrypt"]
          Resource = module.kms_rds.arn
        }
      ]
    })
  }

  tags = local.tags
}

# =============================================================================
# 4. DATA LAYER
# =============================================================================

# Aurora PostgreSQL clusters (for_each pattern — add more entries to locals map)
module "rds_aurora" {
  source = "../../../modules/regional/data/rds-aurora"

  for_each = local.databases

  name        = "${var.name}-${each.key}"
  environment = var.environment
  tier        = local.tier

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.sg_database.id]

  engine         = "aurora-postgresql"
  engine_version = "17"
  database_name  = each.value.database_name
  instance_count = each.value.instance_count
  kms_key_id     = module.kms_rds.id

  deletion_protection          = true
  performance_insights_enabled = true

  tags = local.tags
}

# ElastiCache Redis
module "redis" {
  source = "../../../modules/regional/data/elasticache-redis"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  subnet_ids         = module.vpc.data_subnet_ids
  security_group_ids = [module.sg_redis.id]

  node_type      = "cache.r6g.large"
  engine_version = "7.0"
  kms_key_id     = module.kms_general.id

  tags = local.tags
}

# =============================================================================
# 5. MESSAGING
# =============================================================================

# Standard SQS queues (for_each pattern)
module "sqs_standard" {
  source = "../../../modules/regional/messaging/sqs-queue"

  for_each = toset(local.sqs_standard_queues)

  name        = "${var.name}-${each.key}"
  environment = var.environment
  tier        = local.tier

  tags = local.tags
}

# FIFO SQS queues
module "sqs_fifo" {
  source = "../../../modules/regional/messaging/sqs-queue"

  for_each = toset(local.sqs_fifo_queues)

  name        = "${var.name}-${each.key}"
  environment = var.environment
  tier        = local.tier
  fifo_queue  = true

  tags = local.tags
}

# SNS topic for operational alerts
module "sns_alerts" {
  source = "../../../modules/regional/messaging/sns-topic"

  name        = "${var.name}-alerts"
  environment = var.environment
  tier        = local.tier

  tags = local.tags
}

# =============================================================================
# 6. STORAGE
# =============================================================================

module "s3_logs" {
  source = "../../../modules/regional/storage/s3-bucket"

  name        = "${var.name}-logs"
  environment = var.environment
  tier        = local.tier

  tags = local.tags
}

module "s3_assets" {
  source = "../../../modules/regional/storage/s3-bucket"

  name        = "${var.name}-assets"
  environment = var.environment
  tier        = local.tier

  tags = local.tags
}

# CloudFront for static assets
# Uncomment when ALB is available:
# module "cloudfront" {
#   source = "../../../modules/global/cdn/cloudfront-alb"
#
#   name            = var.name
#   environment     = var.environment
#   tier            = local.tier
#   alb_domain_name = "your-alb-dns-name.elb.amazonaws.com"
#   certificate_arn = var.certificate_arn
#   aliases         = [var.domain_name, "www.${var.domain_name}"]
#
#   s3_origins = {
#     assets = {
#       bucket_regional_domain_name = module.s3_assets.bucket_regional_domain_name
#       origin_path                 = ""
#     }
#   }
#
#   tags = local.tags
# }

# =============================================================================
# 7. BACKUP & DR — Local vault + cross-account copy to shared
# =============================================================================

module "backup_vault" {
  source = "../../../modules/regional/security/backup-vault"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  kms_key_arn = module.kms_general.arn

  tags = local.tags
}

module "backup_plan" {
  source = "../../../modules/regional/security/backup-plan"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  vault_name = module.backup_vault.name

  # Backup all resources tagged with Backup=true
  selections = [
    {
      name = "tagged-resources"
      selection_tags = [
        {
          type  = "STRINGEQUALS"
          key   = "Backup"
          value = "true"
        }
      ]
    }
  ]

  # Cross-account copy to shared account's centralized vault
  # Note: requires KMS cross-account policy on shared vault key
  # copy_action_destination_vault_arn = var.backup_destination_vault_arn
  # copy_action_kms_key_arn          = var.shared_backup_kms_key_arn

  tags = local.tags
}

# =============================================================================
# 8. OBSERVABILITY
# =============================================================================

module "cloudwatch_logs" {
  source = "../../../modules/regional/observability/cloudwatch-logs"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  tags = local.tags
}

module "cloudwatch_alarms" {
  source = "../../../modules/regional/observability/cloudwatch-alarms"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  alarm_actions = [module.sns_alerts.arn]

  tags = local.tags
}

# =============================================================================
# 9. DNS
# =============================================================================

module "route53" {
  source = "../../../modules/global/dns/route53-zones"

  name        = var.name
  environment = var.environment
  tier        = local.tier

  public_zones = {
    primary = {
      domain_name = var.domain_name
    }
  }

  private_zones = {
    internal = {
      domain_name = "internal.${var.domain_name}"
      vpc_ids     = [module.vpc.id]
    }
  }

  tags = local.tags
}

# =============================================================================
# OUTPUTS
# =============================================================================

# Network
output "vpc_id" {
  description = "Application VPC ID"
  value       = module.vpc.id
}

# Compute
output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks_cluster.config.endpoint
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks_cluster.name
}

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = module.ecr.config.repository_url
}

# Data
output "rds_endpoints" {
  description = "RDS Aurora cluster endpoints"
  value       = { for k, v in module.rds_aurora : k => v.config.endpoint }
}

output "redis_endpoint" {
  description = "ElastiCache Redis endpoint"
  value       = module.redis.config.primary_endpoint_address
}

# Messaging
output "sqs_standard_urls" {
  description = "Standard SQS queue URLs"
  value       = { for k, v in module.sqs_standard : k => v.id }
}

output "sqs_fifo_urls" {
  description = "FIFO SQS queue URLs"
  value       = { for k, v in module.sqs_fifo : k => v.id }
}

output "sns_alerts_arn" {
  description = "SNS alerts topic ARN"
  value       = module.sns_alerts.arn
}

# Storage
output "s3_logs_bucket" {
  description = "Logs S3 bucket name"
  value       = module.s3_logs.name
}

output "s3_assets_bucket" {
  description = "Assets S3 bucket name"
  value       = module.s3_assets.name
}

# DNS
output "route53_public_zone_id" {
  description = "Route53 public zone ID"
  value       = module.route53.public_zone_ids
}

# Summary
output "summary" {
  description = "Platform summary"
  value = {
    vpc_id          = module.vpc.id
    eks_cluster     = module.eks_cluster.name
    database_count  = length(local.databases)
    sqs_queue_count = length(local.sqs_standard_queues) + length(local.sqs_fifo_queues)
    backup_vault    = module.backup_vault.name
  }
}
