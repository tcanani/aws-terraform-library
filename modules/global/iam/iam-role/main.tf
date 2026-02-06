# =============================================================================
# IAM Role Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  name        = local.name_prefix
  description = local.description
  path        = var.path

  assume_role_policy    = var.assume_role_policy
  max_session_duration  = local.max_session_duration
  force_detach_policies = local.force_detach_policies
  permissions_boundary  = var.permissions_boundary_arn

  tags = merge(local.tags, {
    Name = local.name_prefix
  })
}

# -----------------------------------------------------------------------------
# Managed Policy Attachments
# -----------------------------------------------------------------------------

resource "aws_iam_role_policy_attachment" "this" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

# -----------------------------------------------------------------------------
# Inline Policies
# -----------------------------------------------------------------------------

resource "aws_iam_role_policy" "this" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.id
  policy = each.value
}
