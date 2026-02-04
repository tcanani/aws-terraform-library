# =============================================================================
# AWS Organizations Module - Main
# =============================================================================

# -----------------------------------------------------------------------------
# Organization
# -----------------------------------------------------------------------------

resource "aws_organizations_organization" "this" {
  feature_set = var.feature_set

  aws_service_access_principals = local.aws_service_access_principals
  enabled_policy_types          = local.enabled_policy_types
}

# -----------------------------------------------------------------------------
# Organizational Units (root-level)
# -----------------------------------------------------------------------------

resource "aws_organizations_organizational_unit" "root_level" {
  for_each = {
    for name, config in local.organizational_units : name => config
    if config.parent_name == null
  }

  name      = each.key
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = merge(local.tags, {
    Name = each.key
  })
}

# -----------------------------------------------------------------------------
# Organizational Units (nested - one level deep)
# -----------------------------------------------------------------------------

resource "aws_organizations_organizational_unit" "nested" {
  for_each = {
    for name, config in local.organizational_units : name => config
    if config.parent_name != null
  }

  name      = each.key
  parent_id = aws_organizations_organizational_unit.root_level[each.value.parent_name].id

  tags = merge(local.tags, {
    Name = each.key
  })
}

# -----------------------------------------------------------------------------
# Accounts
# -----------------------------------------------------------------------------

resource "aws_organizations_account" "this" {
  for_each = var.accounts

  name      = each.key
  email     = each.value.email
  role_name = each.value.role_name

  iam_user_access_to_billing = each.value.iam_user_access_to_billing
  close_on_deletion          = each.value.close_on_deletion

  parent_id = each.value.ou_name != null ? (
    contains(keys(aws_organizations_organizational_unit.root_level), each.value.ou_name)
    ? aws_organizations_organizational_unit.root_level[each.value.ou_name].id
    : aws_organizations_organizational_unit.nested[each.value.ou_name].id
  ) : aws_organizations_organization.this.roots[0].id

  tags = merge(local.tags, {
    Name = each.key
  })

  lifecycle {
    ignore_changes = [role_name]
  }
}

# -----------------------------------------------------------------------------
# Service Control Policies
# -----------------------------------------------------------------------------

resource "aws_organizations_policy" "custom" {
  for_each = var.service_control_policies

  name        = "${var.name}-${each.key}"
  description = each.value.description
  type        = "SERVICE_CONTROL_POLICY"
  content     = each.value.content

  tags = merge(local.tags, {
    Name = "${var.name}-${each.key}"
  })
}

resource "aws_organizations_policy_attachment" "custom" {
  for_each = {
    for item in flatten([
      for policy_name, policy in var.service_control_policies : [
        for target_id in policy.target_ids : {
          key       = "${policy_name}-${target_id}"
          policy_id = aws_organizations_policy.custom[policy_name].id
          target_id = target_id
        }
      ]
    ]) : item.key => item
  }

  policy_id = each.value.policy_id
  target_id = each.value.target_id
}

# -----------------------------------------------------------------------------
# Built-in SCP: Deny Leave Organization
# -----------------------------------------------------------------------------

resource "aws_organizations_policy" "deny_leave_org" {
  count = var.create_deny_leave_org_scp ? 1 : 0

  name        = "${var.name}-deny-leave-organization"
  description = "Prevents member accounts from leaving the organization"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyLeaveOrganization"
        Effect   = "Deny"
        Action   = "organizations:LeaveOrganization"
        Resource = "*"
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${var.name}-deny-leave-organization"
  })
}

resource "aws_organizations_policy_attachment" "deny_leave_org" {
  count = var.create_deny_leave_org_scp ? 1 : 0

  policy_id = aws_organizations_policy.deny_leave_org[0].id
  target_id = aws_organizations_organization.this.roots[0].id
}

# -----------------------------------------------------------------------------
# Built-in SCP: Deny Root Access in Member Accounts
# -----------------------------------------------------------------------------

resource "aws_organizations_policy" "deny_root_access" {
  count = local.deny_root_access ? 1 : 0

  name        = "${var.name}-deny-root-access"
  description = "Denies root user access in member accounts"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyRootAccess"
        Effect   = "Deny"
        Action   = "*"
        Resource = "*"
        Condition = {
          StringLike = {
            "aws:PrincipalArn" = "arn:aws:iam::*:root"
          }
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${var.name}-deny-root-access"
  })
}

resource "aws_organizations_policy_attachment" "deny_root_access" {
  count = local.deny_root_access ? 1 : 0

  policy_id = aws_organizations_policy.deny_root_access[0].id
  target_id = aws_organizations_organization.this.roots[0].id
}
