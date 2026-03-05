# =============================================================================
# Step Functions Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Execution Role (conditional)
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-sfn-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "states.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-sfn-role"
  })
}

# CloudWatch Logs policy (when logging is enabled)
resource "aws_iam_role_policy" "logging" {
  count = local.create_role && local.logging_enabled ? 1 : 0

  name = "${local.name_prefix}-sfn-logging"
  role = aws_iam_role.this[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogDelivery",
          "logs:CreateLogStream",
          "logs:GetLogDelivery",
          "logs:UpdateLogDelivery",
          "logs:DeleteLogDelivery",
          "logs:ListLogDeliveries",
          "logs:PutLogEvents",
          "logs:PutResourcePolicy",
          "logs:DescribeResourcePolicies",
          "logs:DescribeLogGroups"
        ]
        Resource = "*"
      }
    ]
  })
}

# X-Ray tracing policy (when tracing is enabled)
resource "aws_iam_role_policy_attachment" "xray" {
  count = local.create_role && local.tracing_enabled ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

# Additional user-provided policies
resource "aws_iam_role_policy_attachment" "additional" {
  for_each = local.create_role ? toset(var.additional_policy_arns) : toset([])

  role       = aws_iam_role.this[0].name
  policy_arn = each.value
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group (conditional - only when logging is enabled)
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  count = local.logging_enabled ? 1 : 0

  name              = "/aws/vendedlogs/states/${local.state_machine_name}"
  retention_in_days = local.log_retention_days

  tags = merge(local.tags, {
    Name = "/aws/vendedlogs/states/${local.state_machine_name}"
  })
}

# -----------------------------------------------------------------------------
# Step Functions State Machine
# -----------------------------------------------------------------------------

resource "aws_sfn_state_machine" "this" {
  name       = local.state_machine_name
  role_arn   = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
  definition = var.definition
  type       = local.type
  publish    = var.publish

  # Logging (conditional)
  dynamic "logging_configuration" {
    for_each = local.logging_enabled ? [1] : []
    content {
      log_destination        = "${aws_cloudwatch_log_group.this[0].arn}:*"
      include_execution_data = local.include_execution_data
      level                  = local.logging_level
    }
  }

  # Tracing
  tracing_configuration {
    enabled = local.tracing_enabled
  }

  # Encryption (conditional)
  dynamic "encryption_configuration" {
    for_each = var.kms_key_arn != null ? [1] : []
    content {
      kms_key_id                        = var.kms_key_arn
      type                              = "CUSTOMER_MANAGED_KMS_KEY"
      kms_data_key_reuse_period_seconds = 300
    }
  }

  tags = merge(local.tags, {
    Name = local.state_machine_name
  })

  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy.logging,
    aws_iam_role_policy_attachment.xray,
    aws_iam_role_policy_attachment.additional,
  ]
}
