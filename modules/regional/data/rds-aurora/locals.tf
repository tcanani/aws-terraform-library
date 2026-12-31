# =============================================================================
# RDS Aurora Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      engine_mode                           = "serverless"
      serverless_min_capacity               = 0.5
      serverless_max_capacity               = 1
      instance_class                        = "db.t3.micro"
      instance_count                        = 1
      multi_az                              = false
      backup_retention_period               = 1
      deletion_protection                   = false
      performance_insights_enabled          = false
      performance_insights_retention_period = 7
    }
    starter = {
      engine_mode                           = "serverless"
      serverless_min_capacity               = 0.5
      serverless_max_capacity               = 2
      instance_class                        = "db.serverless"
      instance_count                        = 1
      multi_az                              = false
      backup_retention_period               = 7
      deletion_protection                   = false
      performance_insights_enabled          = false
      performance_insights_retention_period = 7
    }
    standard = {
      engine_mode                           = "serverless"
      serverless_min_capacity               = 0.5
      serverless_max_capacity               = 8
      instance_class                        = "db.serverless"
      instance_count                        = 2
      multi_az                              = true
      backup_retention_period               = 30
      deletion_protection                   = true
      performance_insights_enabled          = true
      performance_insights_retention_period = 7
    }
    enterprise = {
      engine_mode                           = "provisioned"
      serverless_min_capacity               = 0.5
      serverless_max_capacity               = 16
      instance_class                        = "db.r6g.large"
      instance_count                        = 2
      multi_az                              = true
      backup_retention_period               = 35 # maximum allowed by RDS
      deletion_protection                   = true
      performance_insights_enabled          = true
      performance_insights_retention_period = 31
    }
  }

  defaults = {
    engine_mode                           = "serverless"
    serverless_min_capacity               = 0.5
    serverless_max_capacity               = 2
    instance_class                        = "db.serverless"
    instance_count                        = 1
    multi_az                              = false
    backup_retention_period               = 7
    deletion_protection                   = false
    performance_insights_enabled          = false
    performance_insights_retention_period = 7
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  manage_password = var.manage_master_user_password && nonsensitive(var.master_password == null)
  master_password = local.manage_password ? null : coalesce(var.master_password, one(random_password.master[*].result))

  engine_mode             = coalesce(var.engine_mode, local.tier_config.engine_mode)
  is_serverless           = local.engine_mode == "serverless"
  serverless_min_capacity = coalesce(var.serverless_min_capacity, local.tier_config.serverless_min_capacity)
  serverless_max_capacity = coalesce(var.serverless_max_capacity, local.tier_config.serverless_max_capacity)
  instance_class          = local.is_serverless ? "db.serverless" : coalesce(var.instance_class, local.tier_config.instance_class)
  instance_count          = coalesce(var.instance_count, local.tier_config.instance_count)

  multi_az                              = coalesce(var.multi_az, local.tier_config.multi_az)
  backup_retention_period               = coalesce(var.backup_retention_period, local.tier_config.backup_retention_period)
  deletion_protection                   = coalesce(var.deletion_protection, local.tier_config.deletion_protection)
  performance_insights_enabled          = coalesce(var.performance_insights_enabled, local.tier_config.performance_insights_enabled)
  performance_insights_retention_period = coalesce(var.performance_insights_retention_period, local.tier_config.performance_insights_retention_period)

  # ---------------------------------------------------------------------------
  # Engine Configuration
  # ---------------------------------------------------------------------------
  is_postgresql = var.engine == "aurora-postgresql"

  default_port = local.is_postgresql ? 5432 : 3306
  port         = coalesce(var.port, local.default_port)

  # Default log exports
  default_log_exports = local.is_postgresql ? ["postgresql"] : ["error", "slowquery"]
  enabled_cloudwatch_logs_exports = coalesce(
    var.enabled_cloudwatch_logs_exports,
    local.default_log_exports
  )

  # Parameter family — derived from the actual engine version via data source
  # This auto-adapts when AWS releases new default versions (PG 17 → 18, etc.)
  engine_family = data.aws_rds_engine_version.this.parameter_group_family

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix          = "${var.name}-${var.environment}"
  cluster_identifier   = "${local.name_prefix}-aurora"
  subnet_group_name    = "${local.name_prefix}-aurora-subnet"
  parameter_group_name = "${local.name_prefix}-aurora-params"

  database_name = coalesce(
    var.database_name,
    replace(var.name, "-", "_")
  )

  final_snapshot_identifier = coalesce(
    var.final_snapshot_identifier,
    "${local.cluster_identifier}-final-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "rds-aurora"
    Tier        = var.tier != null ? var.tier : "custom"
    Engine      = var.engine
  }

  tags = merge(local.default_tags, var.tags)
}
