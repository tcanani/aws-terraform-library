# =============================================================================
# RDS Aurora Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Random Password (if RDS does not manage it and none was given)
# -----------------------------------------------------------------------------

resource "random_password" "master" {
  count = !local.manage_password && var.master_password == null ? 1 : 0

  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# -----------------------------------------------------------------------------
# Discover default engine version (when engine_version is null)
# -----------------------------------------------------------------------------

data "aws_rds_engine_version" "this" {
  engine           = var.engine
  version          = var.engine_version
  default_only     = var.engine_version == null
  include_all      = var.engine_version != null
  has_major_target = false
  has_minor_target = false
}

# -----------------------------------------------------------------------------
# DB Subnet Group
# -----------------------------------------------------------------------------

resource "aws_db_subnet_group" "this" {
  name        = local.subnet_group_name
  description = "Subnet group for ${local.cluster_identifier}"
  subnet_ids  = var.subnet_ids

  tags = merge(local.tags, {
    Name = local.subnet_group_name
  })
}

# -----------------------------------------------------------------------------
# Cluster Parameter Group
# -----------------------------------------------------------------------------

resource "aws_rds_cluster_parameter_group" "this" {
  name        = "${local.parameter_group_name}-cluster"
  family      = local.engine_family
  description = "Cluster parameter group for ${local.cluster_identifier}"

  dynamic "parameter" {
    for_each = var.cluster_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(local.tags, {
    Name = "${local.parameter_group_name}-cluster"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Instance Parameter Group
# -----------------------------------------------------------------------------

resource "aws_db_parameter_group" "this" {
  name        = "${local.parameter_group_name}-instance"
  family      = local.engine_family
  description = "Instance parameter group for ${local.cluster_identifier}"

  dynamic "parameter" {
    for_each = var.instance_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(local.tags, {
    Name = "${local.parameter_group_name}-instance"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# IAM Role for Enhanced Monitoring
# -----------------------------------------------------------------------------

resource "aws_iam_role" "monitoring" {
  count = var.monitoring_interval > 0 ? 1 : 0

  name = "${local.name_prefix}-aurora-monitoring"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-aurora-monitoring"
  })
}

resource "aws_iam_role_policy_attachment" "monitoring" {
  count = var.monitoring_interval > 0 ? 1 : 0

  role       = aws_iam_role.monitoring[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# -----------------------------------------------------------------------------
# Aurora Cluster
# -----------------------------------------------------------------------------

resource "aws_rds_cluster" "this" {
  cluster_identifier = local.cluster_identifier

  engine         = var.engine
  engine_version = var.engine_version
  engine_mode    = "provisioned" # Always provisioned for Aurora v2

  database_name   = local.database_name
  master_username = var.master_username
  master_password = local.manage_password ? null : local.master_password

  manage_master_user_password   = local.manage_password ? true : null
  master_user_secret_kms_key_id = local.manage_password ? var.master_user_secret_kms_key_id : null

  port = local.port

  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = var.security_group_ids
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this.name

  availability_zones = var.availability_zones

  storage_encrypted = var.storage_encrypted
  kms_key_id        = var.kms_key_id

  iam_database_authentication_enabled = var.iam_database_authentication_enabled

  backup_retention_period      = local.backup_retention_period
  preferred_backup_window      = var.preferred_backup_window
  preferred_maintenance_window = var.preferred_maintenance_window
  copy_tags_to_snapshot        = var.copy_tags_to_snapshot

  deletion_protection       = local.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : local.final_snapshot_identifier

  enabled_cloudwatch_logs_exports = local.enabled_cloudwatch_logs_exports

  # Serverless v2 scaling configuration
  dynamic "serverlessv2_scaling_configuration" {
    for_each = local.is_serverless ? [1] : []
    content {
      min_capacity = local.serverless_min_capacity
      max_capacity = local.serverless_max_capacity
    }
  }

  tags = merge(local.tags, {
    Name = local.cluster_identifier
  })

  lifecycle {
    ignore_changes = [
      availability_zones,
      final_snapshot_identifier
    ]
  }
}

# -----------------------------------------------------------------------------
# Aurora Instances
# -----------------------------------------------------------------------------

resource "aws_rds_cluster_instance" "this" {
  count = local.instance_count

  identifier         = "${local.cluster_identifier}-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.this.id

  engine         = var.engine
  engine_version = var.engine_version
  instance_class = local.instance_class

  db_parameter_group_name = aws_db_parameter_group.this.name

  publicly_accessible = false
  ca_cert_identifier  = "rds-ca-rsa2048-g1"

  performance_insights_enabled          = local.performance_insights_enabled
  performance_insights_retention_period = local.performance_insights_enabled ? local.performance_insights_retention_period : null
  performance_insights_kms_key_id       = local.performance_insights_enabled ? var.performance_insights_kms_key_id : null

  monitoring_interval = var.monitoring_interval
  monitoring_role_arn = var.monitoring_interval > 0 ? aws_iam_role.monitoring[0].arn : null

  copy_tags_to_snapshot = var.copy_tags_to_snapshot

  tags = merge(local.tags, {
    Name = "${local.cluster_identifier}-${count.index + 1}"
  })
}
