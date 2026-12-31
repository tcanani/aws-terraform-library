# =============================================================================
# RDS Instance Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      instance_class               = "db.t3.micro"
      allocated_storage            = 20
      storage_type                 = "gp3"
      iops                         = null
      multi_az                     = false
      backup_retention_period      = 1
      deletion_protection          = false
      performance_insights_enabled = false
    }
    starter = {
      instance_class               = "db.t3.micro"
      allocated_storage            = 20
      storage_type                 = "gp3"
      iops                         = null
      multi_az                     = false
      backup_retention_period      = 7
      deletion_protection          = false
      performance_insights_enabled = false
    }
    standard = {
      instance_class               = "db.t3.small"
      allocated_storage            = 50
      storage_type                 = "gp3"
      iops                         = null
      multi_az                     = true
      backup_retention_period      = 14
      deletion_protection          = false
      performance_insights_enabled = true
    }
    enterprise = {
      instance_class               = "db.r6g.large"
      allocated_storage            = 100
      storage_type                 = "io1"
      iops                         = 3000
      multi_az                     = true
      backup_retention_period      = 35
      deletion_protection          = true
      performance_insights_enabled = true
    }
  }

  defaults = {
    instance_class               = "db.t3.micro"
    allocated_storage            = 20
    storage_type                 = "gp3"
    iops                         = null
    multi_az                     = false
    backup_retention_period      = 7
    deletion_protection          = false
    performance_insights_enabled = false
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  instance_class               = coalesce(var.instance_class, local.tier_config.instance_class)
  allocated_storage            = coalesce(var.allocated_storage, local.tier_config.allocated_storage)
  storage_type                 = coalesce(var.storage_type, local.tier_config.storage_type)
  iops                         = var.iops != null ? var.iops : local.tier_config.iops
  multi_az                     = coalesce(var.multi_az, local.tier_config.multi_az)
  backup_retention_period      = coalesce(var.backup_retention_period, local.tier_config.backup_retention_period)
  deletion_protection          = coalesce(var.deletion_protection, local.tier_config.deletion_protection)
  performance_insights_enabled = coalesce(var.performance_insights_enabled, local.tier_config.performance_insights_enabled)

  # IOPS only applies to io1/io2 storage types
  effective_iops = contains(["io1", "io2"], local.storage_type) ? local.iops : null

  # Create parameter group only if family is specified
  create_parameter_group = var.parameter_group_family != null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix          = "${var.name}-${var.environment}"
  db_identifier        = local.name_prefix
  subnet_group_name    = "${local.name_prefix}-subnet-group"
  parameter_group_name = "${local.name_prefix}-params"
  final_snapshot_id    = coalesce(var.final_snapshot_identifier, "${local.name_prefix}-final-snapshot")

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "rds-instance"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
