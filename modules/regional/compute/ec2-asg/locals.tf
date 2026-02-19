# =============================================================================
# EC2 ASG Module - Locals (Tier Resolution)
# =============================================================================

# -----------------------------------------------------------------------------
# Data Sources
# -----------------------------------------------------------------------------

# Get latest Amazon Linux 2023 AMI if not specified
data "aws_ami" "amazon_linux" {
  count = var.ami_id == null ? 1 : 0

  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      instance_types             = ["t3.micro"]
      min_size                   = 1
      max_size                   = 1
      enable_spot                = false
      on_demand_base_capacity    = 1
      enable_detailed_monitoring = false
      root_volume_size           = 30
      root_volume_type           = "gp3"
      enable_cpu_scaling         = false
      cpu_target_value           = 70
      scale_in_cooldown          = 300
      scale_out_cooldown         = 60
    }
    starter = {
      instance_types             = ["t3.small", "t3.medium"]
      min_size                   = 1
      max_size                   = 2
      enable_spot                = false
      on_demand_base_capacity    = 1
      enable_detailed_monitoring = false
      root_volume_size           = 30
      root_volume_type           = "gp3"
      enable_cpu_scaling         = true
      cpu_target_value           = 70
      scale_in_cooldown          = 300
      scale_out_cooldown         = 60
    }
    standard = {
      instance_types             = ["t3.medium", "t3.large"]
      min_size                   = 2
      max_size                   = 6
      enable_spot                = false
      on_demand_base_capacity    = 2
      enable_detailed_monitoring = true
      root_volume_size           = 30
      root_volume_type           = "gp3"
      enable_cpu_scaling         = true
      cpu_target_value           = 70
      scale_in_cooldown          = 300
      scale_out_cooldown         = 60
    }
    enterprise = {
      instance_types             = ["m5.large", "m5.xlarge", "c5.large"]
      min_size                   = 3
      max_size                   = 10
      enable_spot                = true
      on_demand_base_capacity    = 2
      enable_detailed_monitoring = true
      root_volume_size           = 50
      root_volume_type           = "gp3"
      enable_cpu_scaling         = true
      cpu_target_value           = 60
      scale_in_cooldown          = 300
      scale_out_cooldown         = 30
    }
  }

  defaults = {
    instance_types             = ["t3.small", "t3.medium"]
    min_size                   = 1
    max_size                   = 2
    enable_spot                = false
    on_demand_base_capacity    = 1
    enable_detailed_monitoring = false
    root_volume_size           = 20
    root_volume_type           = "gp3"
    enable_cpu_scaling         = false
    cpu_target_value           = 70
    scale_in_cooldown          = 300
    scale_out_cooldown         = 60
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  ami_id                     = var.ami_id != null ? var.ami_id : data.aws_ami.amazon_linux[0].id
  instance_types             = var.instance_types != null ? var.instance_types : local.tier_config.instance_types
  min_size                   = coalesce(var.min_size, local.tier_config.min_size)
  max_size                   = coalesce(var.max_size, local.tier_config.max_size)
  desired_capacity           = coalesce(var.desired_capacity, local.min_size)
  enable_spot                = coalesce(var.enable_spot, local.tier_config.enable_spot)
  on_demand_base_capacity    = coalesce(var.on_demand_base_capacity, local.tier_config.on_demand_base_capacity)
  enable_detailed_monitoring = coalesce(var.enable_detailed_monitoring, local.tier_config.enable_detailed_monitoring)
  root_volume_size           = coalesce(var.root_volume_size, local.tier_config.root_volume_size)
  root_volume_type           = coalesce(var.root_volume_type, local.tier_config.root_volume_type)
  enable_cpu_scaling         = coalesce(var.enable_cpu_scaling, local.tier_config.enable_cpu_scaling)
  cpu_target_value           = coalesce(var.cpu_target_value, local.tier_config.cpu_target_value)
  scale_in_cooldown          = coalesce(var.scale_in_cooldown, local.tier_config.scale_in_cooldown)
  scale_out_cooldown         = coalesce(var.scale_out_cooldown, local.tier_config.scale_out_cooldown)

  # User data handling
  user_data = var.user_data_base64 != null ? var.user_data_base64 : (
    var.user_data != null ? base64encode(var.user_data) : null
  )

  # ---------------------------------------------------------------------------
  # Mixed Instances Policy
  # ---------------------------------------------------------------------------
  use_mixed_instances = local.enable_spot || length(local.instance_types) > 1

  # Launch template overrides for mixed instances
  launch_template_overrides = [
    for instance_type in local.instance_types : {
      instance_type = instance_type
    }
  ]

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  asg_name    = "${local.name_prefix}-asg"
  lt_name     = "${local.name_prefix}-lt"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "ec2-asg"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # Tags for ASG propagation (convert map to list format)
  asg_tags = [
    for key, value in merge(local.tags, var.instance_tags, { Name = "${local.name_prefix}-instance" }) : {
      key                 = key
      value               = value
      propagate_at_launch = true
    }
  ]
}
