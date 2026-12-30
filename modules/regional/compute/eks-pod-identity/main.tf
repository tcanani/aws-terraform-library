# =============================================================================
# EKS Pod Identity Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

# The conditions match the session tags that EKS Pod Identity sends, so the role
# is useless to any other cluster, namespace or ServiceAccount.
resource "aws_iam_role" "this" {
  name                 = local.role_name
  permissions_boundary = var.permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = ["sts:AssumeRole", "sts:TagSession"]
        Principal = { Service = "pods.eks.amazonaws.com" }
        Condition = {
          StringEquals = {
            "aws:RequestTag/eks-cluster-arn"            = var.cluster_arn
            "aws:RequestTag/kubernetes-namespace"       = var.service_account_namespace
            "aws:RequestTag/kubernetes-service-account" = var.service_account_name
          }
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = local.role_name
  })
}

resource "aws_iam_role_policy_attachment" "this" {
  # count, not for_each: the policies may be created in the same apply.
  count = length(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = var.managed_policy_arns[count.index]
}

resource "aws_iam_role_policy" "this" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.id
  policy = each.value
}

# -----------------------------------------------------------------------------
# Pod Identity Association
# -----------------------------------------------------------------------------

resource "aws_eks_pod_identity_association" "this" {
  cluster_name    = local.cluster_name
  namespace       = var.service_account_namespace
  service_account = var.service_account_name
  role_arn        = aws_iam_role.this.arn

  tags = merge(local.tags, {
    Name = local.role_name
  })
}
