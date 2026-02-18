# =============================================================================
# EKS Node Group Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      instance_types = ["t3.medium"]
      desired_size   = 1
      min_size       = 1
      max_size       = 2
      disk_size      = 20
      capacity_type  = "ON_DEMAND"
      ami_type       = "AL2023_x86_64_STANDARD"
    }
    starter = {
      instance_types = ["t3.medium"]
      desired_size   = 2
      min_size       = 1
      max_size       = 3
      disk_size      = 20
      capacity_type  = "ON_DEMAND"
      ami_type       = "AL2023_x86_64_STANDARD"
    }
    standard = {
      instance_types = ["t3.large", "m5.large"]
      desired_size   = 2
      min_size       = 2
      max_size       = 6
      disk_size      = 50
      capacity_type  = "ON_DEMAND"
      ami_type       = "AL2023_x86_64_STANDARD"
    }
    enterprise = {
      instance_types = ["m5.xlarge", "c5.xlarge"]
      desired_size   = 3
      min_size       = 3
      max_size       = 10
      disk_size      = 100
      capacity_type  = "ON_DEMAND"
      ami_type       = "AL2023_x86_64_STANDARD"
    }
  }

  defaults = {
    instance_types = ["t3.medium"]
    desired_size   = 2
    min_size       = 1
    max_size       = 3
    disk_size      = 20
    capacity_type  = "ON_DEMAND"
    ami_type       = "AL2023_x86_64_STANDARD"
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  instance_types  = coalesce(var.instance_types, local.tier_config.instance_types)
  desired_size    = coalesce(var.desired_size, local.tier_config.desired_size)
  min_size        = coalesce(var.min_size, local.tier_config.min_size)
  max_size        = coalesce(var.max_size, local.tier_config.max_size)
  disk_size       = coalesce(var.disk_size, local.tier_config.disk_size)
  capacity_type   = coalesce(var.capacity_type, local.tier_config.capacity_type)
  ami_type        = coalesce(var.ami_type, local.tier_config.ami_type)
  node_group_name = coalesce(var.node_group_name, "${local.name_prefix}-nodes")

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "eks-node-group"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
