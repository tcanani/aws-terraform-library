# =============================================================================
# VPC Module - Locals (Tier Resolution)
# =============================================================================

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      az_count                 = 2
      enable_flow_logs         = false
      flow_logs_destination    = "s3"
      flow_logs_retention_days = 1
    }
    starter = {
      az_count                 = 2
      enable_flow_logs         = true
      flow_logs_destination    = "s3"
      flow_logs_retention_days = 7
    }
    standard = {
      az_count                 = 3
      enable_flow_logs         = true
      flow_logs_destination    = "s3"
      flow_logs_retention_days = 30
    }
    enterprise = {
      az_count                 = 3
      enable_flow_logs         = true
      flow_logs_destination    = "both"
      flow_logs_retention_days = 90
    }
  }

  # Default values when no tier is specified
  defaults = {
    az_count                 = 2
    enable_flow_logs         = true
    flow_logs_destination    = "s3"
    flow_logs_retention_days = 7
  }

  # Get tier config or defaults
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration (variable override > tier default)
  # ---------------------------------------------------------------------------

  # AZ configuration
  az_count = coalesce(var.az_count, local.tier_config.az_count)
  azs      = var.azs != null ? var.azs : slice(data.aws_availability_zones.available.names, 0, local.az_count)

  # Flow logs configuration
  enable_flow_logs         = coalesce(var.enable_flow_logs, local.tier_config.enable_flow_logs)
  flow_logs_destination    = coalesce(var.flow_logs_destination, local.tier_config.flow_logs_destination)
  flow_logs_retention_days = coalesce(var.flow_logs_retention_days, local.tier_config.flow_logs_retention_days)

  # Flow logs destination flags
  flow_logs_to_s3         = local.enable_flow_logs && contains(["s3", "both"], local.flow_logs_destination)
  flow_logs_to_cloudwatch = local.enable_flow_logs && contains(["cloudwatch", "both"], local.flow_logs_destination)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Subnet CIDR Calculation
  # ---------------------------------------------------------------------------
  # Split VPC CIDR into /20 blocks for subnets
  # Layout: public (0-5), private (6-11), data (12-17)
  # This supports up to 6 AZs with 3 subnet types

  vpc_cidr_prefix = tonumber(split("/", var.cidr_block)[1])
  subnet_newbits  = 20 - local.vpc_cidr_prefix # Results in /20 subnets

  public_subnet_cidrs = var.public_subnet_cidrs != null ? var.public_subnet_cidrs : [
    for i in range(length(local.azs)) : cidrsubnet(var.cidr_block, local.subnet_newbits, i)
  ]

  private_subnet_cidrs = var.private_subnet_cidrs != null ? var.private_subnet_cidrs : [
    for i in range(length(local.azs)) : cidrsubnet(var.cidr_block, local.subnet_newbits, i + 6)
  ]

  data_subnet_cidrs = var.data_subnet_cidrs != null ? var.data_subnet_cidrs : [
    for i in range(length(local.azs)) : cidrsubnet(var.cidr_block, local.subnet_newbits, i + 12)
  ]

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "vpc"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  public_subnet_default_tags = {
    Type = "public"
  }

  private_subnet_default_tags = {
    Type = "private"
  }

  data_subnet_default_tags = {
    Type = "data"
  }
}
