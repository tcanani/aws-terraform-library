# =============================================================================
# Web Tier Composition - Main
# =============================================================================
# Combines: ALB, Target Group, EC2 Auto Scaling Group
# =============================================================================

# -----------------------------------------------------------------------------
# Application Load Balancer
# -----------------------------------------------------------------------------

module "alb" {
  source = "../../modules/regional/load-balancing/alb"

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
  source = "../../modules/regional/load-balancing/target-group"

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
  alb_listener_arn = var.certificate_arn != null ? module.alb.https_listener_arn : module.alb.http_listener_arn
  priority         = 100
  path_patterns    = ["/*"]

  tags = local.tags
}

# -----------------------------------------------------------------------------
# EC2 Auto Scaling Group
# -----------------------------------------------------------------------------

module "asg" {
  source = "../../modules/regional/compute/ec2-asg"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = var.vpc_id
  subnet_ids         = var.private_subnet_ids
  security_group_ids = [var.app_security_group_id]

  # AMI and instance type
  ami_id         = var.ami_id
  instance_types = [local.instance_type]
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
  enable_mixed_instances = var.enable_spot_instances
  spot_instance_types    = var.spot_instance_types
  on_demand_percentage   = var.on_demand_percentage

  # IAM
  iam_instance_profile = var.iam_instance_profile

  # Scaling policies
  enable_cpu_scaling = var.enable_cpu_scaling
  cpu_target_value   = var.cpu_target_value
  scale_in_cooldown  = var.scale_in_cooldown
  scale_out_cooldown = var.scale_out_cooldown

  tags = local.tags
}
