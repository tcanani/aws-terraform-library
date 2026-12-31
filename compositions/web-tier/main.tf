# =============================================================================
# Web Tier Composition - Main
# =============================================================================
# Combines: ALB, Target Group, EC2 (ASG or standalone instance)
# - basic tier: standalone EC2 in public subnet with EIP
# - starter/standard/enterprise: EC2 Auto Scaling Group in private subnets
# =============================================================================

# -----------------------------------------------------------------------------
# Application Load Balancer
# -----------------------------------------------------------------------------

module "alb" {
  source  = "app.terraform.io/canani/module-alb/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = var.vpc_id
  subnet_ids         = var.public_subnet_ids
  security_group_ids = [var.alb_security_group_id]

  enable_deletion_protection = local.deletion_protection
  idle_timeout               = var.idle_timeout

  # HTTPS configuration
  certificate_arn = var.certificate_arn

  # Access logs
  access_logs_bucket = var.access_logs_bucket

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Target Group
# -----------------------------------------------------------------------------

module "target_group" {
  source  = "app.terraform.io/canani/module-target-group/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id   = var.vpc_id
  port     = var.target_port
  protocol = var.target_protocol

  # Health check
  health_check_path    = var.health_check_path
  health_check_matcher = var.health_check_matcher

  # Deregistration
  deregistration_delay = var.deregistration_delay

  # Stickiness
  stickiness_enabled  = var.stickiness_enabled
  stickiness_duration = var.stickiness_duration

  # Listener rule
  listener_arn           = var.certificate_arn != null ? module.alb.https_listener_arn : module.alb.http_listener_arn
  listener_rule_priority = 100
  listener_rule_conditions = {
    path_patterns = ["/*"]
  }

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EC2 Auto Scaling Group (starter/standard/enterprise)
# -----------------------------------------------------------------------------

module "asg" {
  source  = "app.terraform.io/canani/module-ec2-asg/aws"
  version = "~> 1.0"
  count  = local.use_asg ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = var.vpc_id
  subnet_ids         = var.private_subnet_ids
  security_group_ids = [var.app_security_group_id]

  # AMI and instance type
  ami_id         = var.ami_id
  instance_types = distinct(concat([local.instance_type], var.enable_spot_instances ? var.spot_instance_types : []))
  key_name       = var.key_name

  # ASG sizing
  min_size         = local.min_size
  max_size         = local.max_size
  desired_capacity = local.desired_capacity

  # Target group
  target_group_arns = [module.target_group.arn]

  # User data
  user_data = var.user_data

  # Root volume
  root_volume_size = var.root_volume_size

  # Spot instances
  enable_spot          = var.enable_spot_instances
  on_demand_percentage = var.on_demand_percentage

  # CPU scaling
  enable_cpu_scaling = var.enable_cpu_scaling
  cpu_target_value   = var.cpu_target_value
  scale_out_cooldown = var.scale_out_cooldown

  # IAM
  iam_instance_profile_arn = var.iam_instance_profile

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Standalone EC2 Instance (basic tier)
# -----------------------------------------------------------------------------

module "ec2" {
  source  = "app.terraform.io/canani/module-ec2-instance/aws"
  version = "~> 1.0"
  count  = local.use_asg ? 0 : 1

  name        = var.name
  environment = var.environment
  tier        = var.tier

  subnet_id          = local.ec2_subnet_id
  security_group_ids = [var.app_security_group_id]

  # AMI and instance type
  ami_id        = var.ami_id
  instance_type = local.instance_type
  key_name      = var.key_name

  # User data
  user_data = var.user_data

  # Root volume
  root_volume_size = var.root_volume_size

  # EIP — basic tier defaults to true
  associate_eip = true

  # IAM
  iam_instance_profile_arn = var.iam_instance_profile

  tags = local.tags
}

# Register standalone EC2 with target group
resource "aws_lb_target_group_attachment" "ec2" {
  count = local.use_asg ? 0 : 1

  target_group_arn = module.target_group.arn
  target_id        = module.ec2[0].id
  port             = var.target_port
}
