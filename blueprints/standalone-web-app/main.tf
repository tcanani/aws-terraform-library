# =============================================================================
# Standalone Web App Blueprint - Main
# =============================================================================
# Full-stack single-account architecture:
#   Network Stack → Web Tier → Data Tier → Observability
# =============================================================================

# -----------------------------------------------------------------------------
# Network Stack (VPC + NAT + Security Groups)
# -----------------------------------------------------------------------------

module "network" {
  source  = "app.terraform.io/canani/composition-network-stack/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  nat_strategy       = var.nat_strategy
  enable_flow_logs   = var.enable_flow_logs

  # Application port (aligns SG with target group)
  app_port = var.target_port

  # Security groups
  create_alb_security_group      = true
  create_app_security_group      = true
  create_database_security_group = var.create_database
  create_cache_security_group    = var.create_cache

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Web Tier (ALB + Target Group + EC2/ASG)
# -----------------------------------------------------------------------------

module "web" {
  source  = "app.terraform.io/canani/composition-web-tier/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids

  alb_security_group_id = module.network.alb_security_group_id
  app_security_group_id = module.network.app_security_group_id

  # Compute
  ami_id               = var.ami_id
  instance_type        = var.instance_type
  key_name             = var.key_name
  min_size             = var.min_size
  max_size             = var.max_size
  desired_capacity     = var.desired_capacity
  user_data            = var.user_data
  iam_instance_profile = var.iam_instance_profile

  # Load balancer
  certificate_arn   = var.certificate_arn
  health_check_path = var.health_check_path
  target_port       = var.target_port

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Data Tier (RDS Aurora + ElastiCache Redis + Secrets Manager)
# -----------------------------------------------------------------------------

module "data" {
  source  = "app.terraform.io/canani/composition-data-tier/aws"
  version = "~> 1.0"

  name        = var.name
  environment = var.environment
  tier        = var.tier

  vpc_id                     = module.network.vpc_id
  data_subnet_ids            = module.network.data_subnet_ids
  database_security_group_id = module.network.database_security_group_id

  # Database
  create_database          = var.create_database
  database_engine          = var.database_engine
  database_name            = var.database_name
  database_master_username = var.database_master_username
  database_master_password = var.database_master_password
  database_kms_key_id      = var.kms_key_arn

  # Cache
  create_cache            = var.create_cache
  cache_security_group_id = module.network.cache_security_group_id
  cache_kms_key_id        = var.kms_key_arn

  # Secrets
  create_secrets     = true
  secrets_kms_key_id = var.kms_key_arn

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Observability - CloudWatch Logs
# -----------------------------------------------------------------------------

module "logs" {
  source  = "app.terraform.io/canani/module-cloudwatch-logs/aws"
  version = "~> 1.0"
  count  = var.create_observability ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Observability - CloudWatch Alarms
# -----------------------------------------------------------------------------

module "alarms" {
  source  = "app.terraform.io/canani/module-cloudwatch-alarms/aws"
  version = "~> 1.0"
  count  = var.create_observability ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  alarm_actions = local.alarm_actions
  ok_actions    = local.alarm_actions

  # ALB alarms
  alb_alarms = {
    web = {
      alb_arn_suffix          = module.web.alb_arn_suffix
      target_group_arn_suffix = module.web.target_group_arn_suffix
    }
  }

  # EC2/ASG alarms (only when using ASG)
  ec2_alarms = module.web.asg_name != null ? {
    web = {
      autoscaling_group_name = module.web.asg_name
    }
  } : {}

  # RDS alarms
  rds_alarms = var.create_database ? {
    database = {
      db_cluster_identifier = module.data.database_id
    }
  } : {}

  # ElastiCache alarms
  elasticache_alarms = var.create_cache ? {
    cache = {
      replication_group_id = module.data.cache_id
    }
  } : {}

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Observability - CloudWatch Dashboard
# -----------------------------------------------------------------------------

module "dashboard" {
  source  = "app.terraform.io/canani/module-cloudwatch-dashboard/aws"
  version = "~> 1.0"
  count  = var.create_observability ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  alb_config = {
    enabled                 = true
    alb_arn_suffix          = module.web.alb_arn_suffix
    target_group_arn_suffix = module.web.target_group_arn_suffix
  }

  ec2_config = {
    enabled                = module.web.asg_name != null
    autoscaling_group_name = module.web.asg_name
  }

  rds_config = {
    enabled               = var.create_database
    db_cluster_identifier = var.create_database ? module.data.database_id : null
  }

  elasticache_config = {
    enabled              = var.create_cache
    replication_group_id = var.create_cache ? module.data.cache_id : null
  }

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Alarm SNS Topic
# -----------------------------------------------------------------------------

module "alarm_sns_topic" {
  source  = "app.terraform.io/canani/module-sns-topic/aws"
  version = "~> 1.0"
  count  = var.create_alarm_sns_topic ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  display_name = "${var.name}-${var.environment}-alarms"

  # CloudWatch cannot publish to a topic encrypted with the AWS managed key.
  create_kms_key = true

  subscriptions = var.alarm_email != null ? [
    {
      protocol = "email"
      endpoint = var.alarm_email
    }
  ] : []

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Backup Stack
# -----------------------------------------------------------------------------

module "backup" {
  source  = "app.terraform.io/canani/composition-backup-stack/aws"
  version = "~> 1.0"
  count  = var.enable_backup ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  kms_key_arn = var.kms_key_arn
  schedule    = var.backup_schedule
  selections  = local.backup_selections

  tags = local.tags
}
