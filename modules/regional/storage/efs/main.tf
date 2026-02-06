# =============================================================================
# EFS Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# EFS File System
# -----------------------------------------------------------------------------

resource "aws_efs_file_system" "this" {
  creation_token   = "${local.name_prefix}-efs"
  performance_mode = local.performance_mode
  throughput_mode  = local.throughput_mode
  encrypted        = var.encrypted
  kms_key_id       = local.kms_key_id

  provisioned_throughput_in_mibps = local.throughput_mode == "provisioned" ? var.provisioned_throughput_in_mibps : null

  dynamic "lifecycle_policy" {
    for_each = local.lifecycle_policy_transition_to_ia != null ? [1] : []
    content {
      transition_to_ia = local.lifecycle_policy_transition_to_ia
    }
  }

  dynamic "lifecycle_policy" {
    for_each = local.lifecycle_policy_transition_to_primary != null ? [1] : []
    content {
      transition_to_primary_storage_class = local.lifecycle_policy_transition_to_primary
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-efs"
  })
}

# -----------------------------------------------------------------------------
# Security Group for Mount Targets
# -----------------------------------------------------------------------------

resource "aws_security_group" "efs" {
  name        = "${local.name_prefix}-efs-sg"
  description = "Security group for EFS mount targets"
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-efs-sg"
  })
}

resource "aws_security_group_rule" "efs_ingress" {
  for_each = toset(var.allowed_security_group_ids)

  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = each.value
  security_group_id        = aws_security_group.efs.id
  description              = "Allow NFS from ${each.value}"
}

resource "aws_security_group_rule" "efs_egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.efs.id
  description       = "Allow all outbound traffic"
}

# -----------------------------------------------------------------------------
# Mount Targets
# -----------------------------------------------------------------------------

resource "aws_efs_mount_target" "this" {
  for_each = toset(var.subnet_ids)

  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = each.value
  security_groups = [aws_security_group.efs.id]
}

# -----------------------------------------------------------------------------
# Backup Policy
# -----------------------------------------------------------------------------

resource "aws_efs_backup_policy" "this" {
  file_system_id = aws_efs_file_system.this.id

  backup_policy {
    status = local.enable_backup ? "ENABLED" : "DISABLED"
  }
}

# -----------------------------------------------------------------------------
# Access Points
# -----------------------------------------------------------------------------

resource "aws_efs_access_point" "this" {
  for_each = var.access_points

  file_system_id = aws_efs_file_system.this.id

  dynamic "posix_user" {
    for_each = each.value.posix_user != null ? [each.value.posix_user] : []
    content {
      uid            = posix_user.value.uid
      gid            = posix_user.value.gid
      secondary_gids = posix_user.value.secondary_gids
    }
  }

  dynamic "root_directory" {
    for_each = each.value.root_directory != null ? [each.value.root_directory] : []
    content {
      path = root_directory.value.path

      dynamic "creation_info" {
        for_each = root_directory.value.creation_info != null ? [root_directory.value.creation_info] : []
        content {
          owner_uid   = creation_info.value.owner_uid
          owner_gid   = creation_info.value.owner_gid
          permissions = creation_info.value.permissions
        }
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-efs-ap-${each.key}"
  })
}
