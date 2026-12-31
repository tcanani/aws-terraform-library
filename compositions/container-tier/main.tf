# =============================================================================
# Container Tier Composition - Main
# =============================================================================
# Combines: ECR, ECS Cluster, ECS Service, VPC Endpoints
# =============================================================================

# -----------------------------------------------------------------------------
# ECR Repository
# -----------------------------------------------------------------------------

module "ecr" {
  source  = "app.terraform.io/canani/module-ecr/aws"
  version = "~> 1.0"
  count  = var.create_ecr ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  tags = local.tags
}

# -----------------------------------------------------------------------------
# VPC Endpoints (for Fargate in private subnets)
# -----------------------------------------------------------------------------

module "vpc_endpoints" {
  source  = "app.terraform.io/canani/module-vpc-endpoints/aws"
  version = "~> 1.0"
  count  = var.enable_vpc_endpoints ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id     = var.vpc_id
  subnet_ids = local.endpoint_subnet_ids

  interface_endpoints = [
    "ecr.api",
    "ecr.dkr",
    "logs",
    "secretsmanager",
  ]

  gateway_endpoints = ["s3"]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ECS Cluster
# -----------------------------------------------------------------------------

module "ecs_cluster" {
  source  = "app.terraform.io/canani/module-ecs-cluster/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ECS Service
# -----------------------------------------------------------------------------

module "ecs_service" {
  source  = "app.terraform.io/canani/module-ecs-service/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  cluster_id         = module.ecs_cluster.id
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids
  security_group_ids = var.security_group_ids

  container_image = var.container_image
  container_port  = var.container_port

  desired_count      = local.desired_count
  enable_autoscaling = local.enable_autoscaling

  target_group_arn = var.target_group_arn

  environment_variables = var.environment_variables
  secrets               = var.secrets

  tags = local.tags
}
