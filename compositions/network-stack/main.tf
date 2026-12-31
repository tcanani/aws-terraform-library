# =============================================================================
# Network Stack Composition - Main
# =============================================================================
# Combines: VPC, NAT Gateway, Security Groups
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------

module "vpc" {
  source  = "app.terraform.io/canani/module-vpc/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  cidr_block = var.vpc_cidr
  azs        = local.availability_zones

  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support
  enable_flow_logs     = var.enable_flow_logs

  flow_logs_retention_days = var.flow_logs_retention_days

  tags = local.tags
}

# -----------------------------------------------------------------------------
# NAT Gateway
# -----------------------------------------------------------------------------

module "nat" {
  source  = "app.terraform.io/canani/module-nat/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id            = module.vpc.id
  public_subnet_ids = module.vpc.public_subnet_ids

  strategy = local.nat_strategy

  # Pass route table IDs for proper routing
  private_route_table_ids = module.vpc.private_route_table_ids

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ALB Security Group
# -----------------------------------------------------------------------------

module "alb_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"
  count  = var.create_alb_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  type        = "alb"
  description = "Security group for ALB"

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Application Security Group
# -----------------------------------------------------------------------------

module "app_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"
  count  = var.create_app_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  type        = "app"
  description = "Security group for application servers"

  # Allow traffic from ALB on the application port
  app_port                  = var.app_port
  source_security_group_ids = var.create_alb_security_group ? [module.alb_sg[0].id] : []

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Database Security Group
# -----------------------------------------------------------------------------

module "database_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"
  count  = var.create_database_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  type        = "database"
  description = "Security group for databases"

  # Allow traffic from application servers
  source_security_group_ids = var.create_app_security_group ? [module.app_sg[0].id] : []

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Cache Security Group
# -----------------------------------------------------------------------------

module "cache_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"
  count  = var.create_cache_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  type        = "cache"
  description = "Security group for cache (Redis/Memcached)"

  # Allow traffic from application servers
  source_security_group_ids = var.create_app_security_group ? [module.app_sg[0].id] : []

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Bastion Security Group
# -----------------------------------------------------------------------------

module "bastion_sg" {
  source  = "app.terraform.io/canani/module-security-group/aws"
  version = "~> 1.0"
  count  = var.create_bastion_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  type        = "bastion"
  description = "Security group for bastion host"

  allowed_cidr_blocks = var.bastion_allowed_cidrs

  tags = local.tags
}
