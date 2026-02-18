# =============================================================================
# Web Tier Composition - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      use_asg             = false
      instance_type       = "t3.micro"
      min_size            = 1
      max_size            = 1
      desired_capacity    = 1
      deletion_protection = false
    }
    starter = {
      use_asg             = true
      instance_type       = "t3.micro"
      min_size            = 1
      max_size            = 2
      desired_capacity    = 1
      deletion_protection = false
    }
    standard = {
      use_asg             = true
      instance_type       = "t3.small"
      min_size            = 2
      max_size            = 6
      desired_capacity    = 2
      deletion_protection = false
    }
    enterprise = {
      use_asg             = true
      instance_type       = "t3.medium"
      min_size            = 3
      max_size            = 10
      desired_capacity    = 3
      deletion_protection = true
    }
  }

  defaults = local.tier_defaults.standard

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  use_asg             = var.use_asg != null ? var.use_asg : local.tier_config.use_asg
  instance_type       = coalesce(var.instance_type, local.tier_config.instance_type)
  min_size            = coalesce(var.min_size, local.tier_config.min_size)
  max_size            = coalesce(var.max_size, local.tier_config.max_size)
  desired_capacity    = coalesce(var.desired_capacity, local.tier_config.desired_capacity)
  deletion_protection = coalesce(var.enable_deletion_protection, local.tier_config.deletion_protection)

  # EC2 standalone subnet — use first public subnet when not using ASG
  ec2_subnet_id = var.ec2_subnet_id != null ? var.ec2_subnet_id : var.public_subnet_ids[0]

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Composition = "web-tier"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
