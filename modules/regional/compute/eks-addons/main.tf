# =============================================================================
# EKS Addons Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# EKS Addons
# -----------------------------------------------------------------------------

resource "aws_eks_addon" "this" {
  for_each = local.addons

  cluster_name = var.cluster_name
  addon_name   = each.key

  resolve_conflicts_on_create = each.value.resolve_conflicts_on_create
  resolve_conflicts_on_update = each.value.resolve_conflicts_on_update
  addon_version               = each.value.addon_version
  service_account_role_arn    = each.value.service_account_role_arn
  configuration_values        = each.value.configuration_values

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-addon-${each.key}"
  })
}
