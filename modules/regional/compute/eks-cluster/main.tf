# =============================================================================
# EKS Cluster Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Cluster IAM Role
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "cluster_assume_role" {
  count = local.enabled ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cluster" {
  count = local.enabled ? 1 : 0

  name               = "${local.name_prefix}-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.cluster_assume_role[0].json

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eks-cluster-role"
  })
}

resource "aws_iam_role_policy_attachment" "cluster_policy" {
  count = local.enabled ? 1 : 0

  role       = aws_iam_role.cluster[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "vpc_resource_controller" {
  count = local.enabled ? 1 : 0

  role       = aws_iam_role.cluster[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
}

# -----------------------------------------------------------------------------
# KMS Key for Secrets Encryption
# -----------------------------------------------------------------------------

resource "aws_kms_key" "eks" {
  count = local.enabled && local.enable_secrets_encryption && var.kms_key_arn == null ? 1 : 0

  description             = "KMS key for EKS secrets encryption - ${local.cluster_name}"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eks-secrets-key"
  })
}

resource "aws_kms_alias" "eks" {
  count = local.enabled && local.enable_secrets_encryption && var.kms_key_arn == null ? 1 : 0

  name          = "alias/${local.name_prefix}-eks-secrets"
  target_key_id = aws_kms_key.eks[0].key_id
}

locals {
  kms_key_arn = local.enable_secrets_encryption ? coalesce(var.kms_key_arn, try(aws_kms_key.eks[0].arn, null)) : null
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  count = local.enabled && length(local.enabled_cluster_log_types) > 0 ? 1 : 0

  name              = local.log_group_name
  retention_in_days = var.log_retention_days

  tags = merge(local.tags, {
    Name = local.log_group_name
  })
}

# -----------------------------------------------------------------------------
# EKS Cluster
# -----------------------------------------------------------------------------

resource "aws_eks_cluster" "this" {
  count = local.enabled ? 1 : 0

  name     = local.cluster_name
  version  = var.kubernetes_version
  role_arn = aws_iam_role.cluster[0].arn

  vpc_config {
    subnet_ids              = var.subnet_ids
    security_group_ids      = var.security_group_ids
    endpoint_public_access  = local.endpoint_public_access
    endpoint_private_access = local.endpoint_private_access
    public_access_cidrs     = local.endpoint_public_access ? var.public_access_cidrs : null
  }

  enabled_cluster_log_types = local.enabled_cluster_log_types

  dynamic "upgrade_policy" {
    for_each = var.support_type != null ? [1] : []
    content {
      support_type = var.support_type
    }
  }

  dynamic "access_config" {
    for_each = var.authentication_mode != null ? [1] : []
    content {
      authentication_mode                         = var.authentication_mode
      bootstrap_cluster_creator_admin_permissions = var.bootstrap_cluster_creator_admin_permissions
    }
  }

  dynamic "encryption_config" {
    for_each = local.enable_secrets_encryption ? [1] : []
    content {
      provider {
        key_arn = local.kms_key_arn
      }
      resources = ["secrets"]
    }
  }

  tags = merge(local.tags, {
    Name = local.cluster_name
  })

  depends_on = [
    aws_iam_role_policy_attachment.cluster_policy,
    aws_iam_role_policy_attachment.vpc_resource_controller,
    aws_cloudwatch_log_group.this,
  ]

  lifecycle {
    precondition {
      condition     = !local.endpoint_public_access || var.public_access_cidrs != null
      error_message = "Say who can reach the public endpoint with public_access_cidrs, or set endpoint_public_access = false."
    }
  }
}

# -----------------------------------------------------------------------------
# OIDC Provider for IRSA
# -----------------------------------------------------------------------------

data "tls_certificate" "this" {
  count = local.enabled && local.enable_oidc ? 1 : 0

  url = aws_eks_cluster.this[0].identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "this" {
  count = local.enabled && local.enable_oidc ? 1 : 0

  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.this[0].certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.this[0].identity[0].oidc[0].issuer

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eks-oidc"
  })
}

# -----------------------------------------------------------------------------
# Access Entries
# -----------------------------------------------------------------------------

resource "aws_eks_access_entry" "this" {
  for_each = local.enabled ? var.access_entries : {}

  cluster_name      = aws_eks_cluster.this[0].name
  principal_arn     = each.value.principal_arn
  type              = each.value.type
  kubernetes_groups = each.value.kubernetes_groups

  tags = merge(local.tags, {
    Name = "${local.cluster_name}-${each.key}"
  })
}

resource "aws_eks_access_policy_association" "this" {
  for_each = local.enabled ? local.access_policy_associations : {}

  cluster_name  = aws_eks_cluster.this[0].name
  principal_arn = aws_eks_access_entry.this[each.value.entry_key].principal_arn
  policy_arn    = each.value.policy_arn

  access_scope {
    type       = each.value.cluster_wide ? "cluster" : "namespace"
    namespaces = each.value.cluster_wide ? null : each.value.namespaces
  }
}
