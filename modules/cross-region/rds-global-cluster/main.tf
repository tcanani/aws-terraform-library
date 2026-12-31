# =============================================================================
# RDS Global Cluster Module - Main
# =============================================================================
# Creates an Aurora Global Database with optional secondary cluster.
#
# Usage pattern:
# 1. Create primary Aurora cluster using rds-aurora module
# 2. Use this module to create the global cluster and attach primary
# 3. Optionally create secondary cluster in another region
#
# Note: The secondary cluster provider must be configured by the caller
# using provider aliases for the secondary region.
# =============================================================================

# -----------------------------------------------------------------------------
# Global Cluster
# -----------------------------------------------------------------------------

resource "aws_rds_global_cluster" "this" {
  global_cluster_identifier    = local.global_cluster_id
  source_db_cluster_identifier = var.source_cluster_arn
  engine                       = var.engine
  engine_version               = var.engine_version
  deletion_protection          = var.deletion_protection
  force_destroy                = var.environment != "production"
}

# -----------------------------------------------------------------------------
# Secondary Cluster
# -----------------------------------------------------------------------------

resource "aws_rds_cluster" "secondary" {
  count  = var.create_secondary_cluster ? 1 : 0
  region = var.destination_region

  cluster_identifier        = local.secondary_cluster_id
  global_cluster_identifier = aws_rds_global_cluster.this.id
  engine                    = var.engine
  engine_version            = var.engine_version

  db_subnet_group_name   = var.secondary_cluster_db_subnet_group_name
  vpc_security_group_ids = var.secondary_cluster_vpc_security_group_ids
  kms_key_id             = var.secondary_kms_key_id
  storage_encrypted      = true

  # Secondary clusters don't need these
  skip_final_snapshot = true
  deletion_protection = var.deletion_protection

  lifecycle {
    ignore_changes = [
      replication_source_identifier,
    ]
  }

  tags = merge(local.tags, {
    Name = local.secondary_cluster_id
    Role = "secondary"
  })
}

# -----------------------------------------------------------------------------
# Secondary Cluster Instances
# -----------------------------------------------------------------------------

resource "aws_rds_cluster_instance" "secondary" {
  count  = var.create_secondary_cluster ? var.secondary_instance_count : 0
  region = var.destination_region

  identifier         = "${local.secondary_cluster_id}-${count.index}"
  cluster_identifier = aws_rds_cluster.secondary[0].id
  engine             = var.engine
  engine_version     = var.engine_version
  instance_class     = var.secondary_instance_class

  tags = merge(local.tags, {
    Name = "${local.secondary_cluster_id}-${count.index}"
    Role = "secondary"
  })
}

# Without this, a copy that should survive the loss of a region would silently
# stay in the same region as the source.
data "aws_region" "current" {}

check "destination_is_another_region" {
  assert {
    condition     = !var.create_secondary_cluster || coalesce(var.destination_region, data.aws_region.current.region) != data.aws_region.current.region
    error_message = "The destination is in the same region as the source. Set destination_region."
  }
}
