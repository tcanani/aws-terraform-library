# =============================================================================
# EC2 Instance Module - Locals (Tier Resolution)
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
      instance_type              = "t3.micro"
      root_volume_size           = 30
      root_volume_type           = "gp3"
      associate_eip              = true
      enable_detailed_monitoring = false
    }
    starter = {
      instance_type              = "t3.small"
      root_volume_size           = 30
      root_volume_type           = "gp3"
      associate_eip              = false
      enable_detailed_monitoring = false
    }
    standard = {
      instance_type              = "t3.medium"
      root_volume_size           = 50
      root_volume_type           = "gp3"
      associate_eip              = false
      enable_detailed_monitoring = true
    }
    enterprise = {
      instance_type              = "m5.large"
      root_volume_size           = 100
      root_volume_type           = "gp3"
      associate_eip              = false
      enable_detailed_monitoring = true
    }
  }

  defaults = {
    instance_type              = "t3.small"
    root_volume_size           = 30
    root_volume_type           = "gp3"
    associate_eip              = false
    enable_detailed_monitoring = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  ami_id                     = var.ami_id != null ? var.ami_id : data.aws_ami.amazon_linux[0].id
  instance_type              = coalesce(var.instance_type, local.tier_config.instance_type)
  root_volume_size           = coalesce(var.root_volume_size, local.tier_config.root_volume_size)
  root_volume_type           = coalesce(var.root_volume_type, local.tier_config.root_volume_type)
  associate_eip              = coalesce(var.associate_eip, local.tier_config.associate_eip)
  enable_detailed_monitoring = coalesce(var.enable_detailed_monitoring, local.tier_config.enable_detailed_monitoring)

  # User data handling
  user_data = var.user_data_base64 != null ? var.user_data_base64 : (
    var.user_data != null ? base64encode(var.user_data) : null
  )

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix   = "${var.name}-${var.environment}"
  instance_name = "${local.name_prefix}-instance"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "ec2-instance"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
