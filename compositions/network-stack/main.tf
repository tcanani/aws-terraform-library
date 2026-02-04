# =============================================================================
# Network Stack Composition - Main
# =============================================================================
# Combines: VPC, NAT Gateway, Security Groups
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------

module "vpc" {
  source = "../../modules/regional/networking/vpc"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_cidr           = var.vpc_cidr
  availability_zones = local.availability_zones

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
  source = "../../modules/regional/networking/nat"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = module.vpc.id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  strategy = local.nat_strategy

  # Pass route table IDs for proper routing
  private_route_table_ids = module.vpc.private_route_table_ids

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ALB Security Group
# -----------------------------------------------------------------------------

module "alb_sg" {
  source = "../../modules/regional/security/security-group"
  count  = var.create_alb_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  name_suffix = "alb"
  description = "Security group for ALB"
  preset_type = "alb"

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Application Security Group
# -----------------------------------------------------------------------------

module "app_sg" {
  source = "../../modules/regional/security/security-group"
  count  = var.create_app_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  name_suffix = "app"
  description = "Security group for application servers"
  preset_type = "app"

  # Allow traffic from ALB
  preset_source_security_group_id = var.create_alb_security_group ? module.alb_sg[0].id : null

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Database Security Group
# -----------------------------------------------------------------------------

module "database_sg" {
  source = "../../modules/regional/security/security-group"
  count  = var.create_database_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  name_suffix = "database"
  description = "Security group for databases"
  preset_type = "database"

  # Allow traffic from application servers
  preset_source_security_group_id = var.create_app_security_group ? module.app_sg[0].id : null

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Cache Security Group
# -----------------------------------------------------------------------------

module "cache_sg" {
  source = "../../modules/regional/security/security-group"
  count  = var.create_cache_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  name_suffix = "cache"
  description = "Security group for cache (Redis/Memcached)"
  preset_type = "cache"

  # Allow traffic from application servers
  preset_source_security_group_id = var.create_app_security_group ? module.app_sg[0].id : null

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Bastion Security Group
# -----------------------------------------------------------------------------

module "bastion_sg" {
  source = "../../modules/regional/security/security-group"
  count  = var.create_bastion_security_group ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id      = module.vpc.id
  name_suffix = "bastion"
  description = "Security group for bastion host"
  preset_type = "bastion"

  preset_allowed_cidrs = var.bastion_allowed_cidrs

  tags = local.tags
}
