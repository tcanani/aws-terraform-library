# =============================================================================
# IAM Policy Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Policy
# -----------------------------------------------------------------------------

resource "aws_iam_policy" "this" {
  name        = local.name_prefix
  description = local.description
  path        = local.path
  policy      = var.policy

  tags = merge(local.tags, {
    Name = local.name_prefix
  })
}
