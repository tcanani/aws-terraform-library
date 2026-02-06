# =============================================================================
# SSO Permission Set Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Permission Set
# -----------------------------------------------------------------------------

resource "aws_ssoadmin_permission_set" "this" {
  name             = local.name_prefix
  description      = local.description
  instance_arn     = var.instance_arn
  session_duration = local.session_duration
  relay_state      = var.relay_state

  tags = merge(local.tags, {
    Name = local.name_prefix
  })
}

# -----------------------------------------------------------------------------
# Managed Policy Attachments
# -----------------------------------------------------------------------------

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  for_each = toset(var.managed_policy_arns)

  instance_arn       = var.instance_arn
  managed_policy_arn = each.value
  permission_set_arn = aws_ssoadmin_permission_set.this.arn
}

# -----------------------------------------------------------------------------
# Inline Policy
# -----------------------------------------------------------------------------

resource "aws_ssoadmin_permission_set_inline_policy" "this" {
  count = var.inline_policy != null ? 1 : 0

  inline_policy      = var.inline_policy
  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this.arn
}

# -----------------------------------------------------------------------------
# Customer Managed Policy Attachments
# -----------------------------------------------------------------------------

resource "aws_ssoadmin_customer_managed_policy_attachment" "this" {
  for_each = { for idx, policy in var.customer_managed_policy_references : policy.name => policy }

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this.arn

  customer_managed_policy_reference {
    name = each.value.name
    path = each.value.path
  }
}

# -----------------------------------------------------------------------------
# Permissions Boundary
# -----------------------------------------------------------------------------

resource "aws_ssoadmin_permissions_boundary_attachment" "this" {
  count = var.permissions_boundary != null ? 1 : 0

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this.arn

  permissions_boundary {
    managed_policy_arn = var.permissions_boundary.managed_policy_arn

    dynamic "customer_managed_policy_reference" {
      for_each = var.permissions_boundary.customer_managed_policy_reference != null ? [var.permissions_boundary.customer_managed_policy_reference] : []
      content {
        name = customer_managed_policy_reference.value.name
        path = customer_managed_policy_reference.value.path
      }
    }
  }
}

# -----------------------------------------------------------------------------
# Account Assignments
# -----------------------------------------------------------------------------

resource "aws_ssoadmin_account_assignment" "this" {
  for_each = local.assignments_map

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this.arn

  target_id   = each.value.account_id
  target_type = "AWS_ACCOUNT"

  principal_id   = each.value.principal_id
  principal_type = each.value.principal_type
}
