# =============================================================================
# RDS Instance Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# DB Subnet Group
# -----------------------------------------------------------------------------

resource "aws_db_subnet_group" "this" {
  name        = local.subnet_group_name
  description = "Subnet group for ${local.db_identifier}"
  subnet_ids  = var.subnet_ids

  tags = merge(local.tags, {
    Name = local.subnet_group_name
  })
}

# -----------------------------------------------------------------------------
# DB Parameter Group (optional)
# -----------------------------------------------------------------------------

resource "aws_db_parameter_group" "this" {
  count = local.create_parameter_group ? 1 : 0

  name        = local.parameter_group_name
  family      = var.parameter_group_family
  description = "Parameter group for ${local.db_identifier}"

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name  = parameter.key
      value = parameter.value
    }
  }

  tags = merge(local.tags, {
    Name = local.parameter_group_name
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# RDS Instance
# -----------------------------------------------------------------------------

resource "aws_db_instance" "this" {
  identifier = local.db_identifier

  # Engine
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = local.instance_class

  # Storage
  allocated_storage     = local.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = local.storage_type
  iops                  = local.effective_iops
  storage_encrypted     = var.storage_encrypted
  kms_key_id            = var.kms_key_id

  # Database
  db_name  = var.database_name
  username = var.master_username

  manage_master_user_password = var.manage_master_user_password

  # Network
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.security_group_ids
  publicly_accessible    = var.publicly_accessible

  # Parameter group
  parameter_group_name = local.create_parameter_group ? aws_db_parameter_group.this[0].name : null

  # High availability
  multi_az = local.multi_az

  # Backup
  backup_retention_period = local.backup_retention_period
  backup_window           = var.backup_window
  maintenance_window      = var.maintenance_window
  copy_tags_to_snapshot   = var.copy_tags_to_snapshot

  # Protection
  deletion_protection       = local.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : local.final_snapshot_id

  # Monitoring
  performance_insights_enabled = local.performance_insights_enabled
  monitoring_interval          = var.monitoring_interval
  monitoring_role_arn          = var.monitoring_interval > 0 ? var.monitoring_role_arn : null

  # Logs
  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports

  # Miscellaneous
  apply_immediately          = var.apply_immediately
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  ca_cert_identifier         = var.ca_cert_identifier

  tags = merge(local.tags, {
    Name = local.db_identifier
  })

  lifecycle {
    ignore_changes = [
      final_snapshot_identifier,
    ]
  }
}
