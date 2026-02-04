# =============================================================================
# Network Stack Composition - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.vpc.cidr_block
}

# -----------------------------------------------------------------------------
# Subnets
# -----------------------------------------------------------------------------

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "data_subnet_ids" {
  description = "Data subnet IDs"
  value       = module.vpc.data_subnet_ids
}

output "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks"
  value       = module.vpc.public_subnet_cidrs
}

output "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks"
  value       = module.vpc.private_subnet_cidrs
}

output "data_subnet_cidrs" {
  description = "Data subnet CIDR blocks"
  value       = module.vpc.data_subnet_cidrs
}

# -----------------------------------------------------------------------------
# Route Tables
# -----------------------------------------------------------------------------

output "public_route_table_id" {
  description = "Public route table ID"
  value       = module.vpc.public_route_table_id
}

output "private_route_table_ids" {
  description = "Private route table IDs"
  value       = module.vpc.private_route_table_ids
}

# -----------------------------------------------------------------------------
# NAT Gateway
# -----------------------------------------------------------------------------

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = module.nat.nat_gateway_ids
}

output "nat_public_ips" {
  description = "NAT Gateway public IPs"
  value       = module.nat.public_ips
}

# -----------------------------------------------------------------------------
# Security Groups
# -----------------------------------------------------------------------------

output "alb_security_group_id" {
  description = "ALB security group ID"
  value       = var.create_alb_security_group ? module.alb_sg[0].id : null
}

output "app_security_group_id" {
  description = "Application security group ID"
  value       = var.create_app_security_group ? module.app_sg[0].id : null
}

output "database_security_group_id" {
  description = "Database security group ID"
  value       = var.create_database_security_group ? module.database_sg[0].id : null
}

output "cache_security_group_id" {
  description = "Cache security group ID"
  value       = var.create_cache_security_group ? module.cache_sg[0].id : null
}

output "bastion_security_group_id" {
  description = "Bastion security group ID"
  value       = var.create_bastion_security_group ? module.bastion_sg[0].id : null
}

# -----------------------------------------------------------------------------
# All Security Groups (for convenience)
# -----------------------------------------------------------------------------

output "security_group_ids" {
  description = "Map of all security group IDs"
  value = {
    alb      = var.create_alb_security_group ? module.alb_sg[0].id : null
    app      = var.create_app_security_group ? module.app_sg[0].id : null
    database = var.create_database_security_group ? module.database_sg[0].id : null
    cache    = var.create_cache_security_group ? module.cache_sg[0].id : null
    bastion  = var.create_bastion_security_group ? module.bastion_sg[0].id : null
  }
}

# -----------------------------------------------------------------------------
# Availability Zones
# -----------------------------------------------------------------------------

output "availability_zones" {
  description = "Availability zones used"
  value       = local.availability_zones
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this network stack"
  value = {
    tier         = var.tier
    az_count     = local.az_count
    nat_strategy = local.nat_strategy
    flow_logs    = var.enable_flow_logs
    security_groups = {
      alb      = var.create_alb_security_group
      app      = var.create_app_security_group
      database = var.create_database_security_group
      cache    = var.create_cache_security_group
      bastion  = var.create_bastion_security_group
    }
  }
}
