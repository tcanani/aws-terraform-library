# =============================================================================
# EKS Fargate Profile Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM - Fargate Pod Execution Role
# -----------------------------------------------------------------------------

resource "aws_iam_role" "fargate" {
  count = local.enabled ? 1 : 0

  name = "${local.name_prefix}-eks-fargate-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-eks-fargate-role"
  })
}

resource "aws_iam_role_policy_attachment" "fargate_pod_execution" {
  count = local.enabled ? 1 : 0

  role       = aws_iam_role.fargate[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
}

# -----------------------------------------------------------------------------
# EKS Fargate Profile
# -----------------------------------------------------------------------------

resource "aws_eks_fargate_profile" "this" {
  count = local.enabled ? 1 : 0

  cluster_name           = var.cluster_name
  fargate_profile_name   = local.profile_name
  pod_execution_role_arn = aws_iam_role.fargate[0].arn
  subnet_ids             = var.subnet_ids

  dynamic "selector" {
    for_each = var.selectors
    content {
      namespace = selector.value.namespace
      labels    = selector.value.labels
    }
  }

  tags = merge(local.tags, {
    Name = local.profile_name
  })

  depends_on = [
    aws_iam_role_policy_attachment.fargate_pod_execution,
  ]
}
