# =============================================================================
# GuardDuty Module - Main
# =============================================================================

# -----------------------------------------------------------------------------
# GuardDuty Detector
# -----------------------------------------------------------------------------

resource "aws_guardduty_detector" "this" {
  enable                       = true
  finding_publishing_frequency = local.finding_publishing_frequency

  datasources {
    s3_logs {
      enable = local.enable_s3_protection
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = local.enable_malware_protection
        }
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}-guardduty"
  })
}

# -----------------------------------------------------------------------------
# Runtime Monitoring Feature
# -----------------------------------------------------------------------------

resource "aws_guardduty_detector_feature" "runtime_monitoring" {
  count = local.enable_runtime_monitoring ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "RUNTIME_MONITORING"
  status      = "ENABLED"

  additional_configuration {
    name   = "EC2_AGENT_MANAGEMENT"
    status = "ENABLED"
  }

  dynamic "additional_configuration" {
    for_each = local.enable_eks_runtime_monitoring ? [1] : []
    content {
      name   = "EKS_ADDON_MANAGEMENT"
      status = "ENABLED"
    }
  }
}

# -----------------------------------------------------------------------------
# Lambda Protection Feature
# -----------------------------------------------------------------------------

resource "aws_guardduty_detector_feature" "lambda_protection" {
  count = local.enable_lambda_protection ? 1 : 0

  detector_id = aws_guardduty_detector.this.id
  name        = "LAMBDA_NETWORK_LOGS"
  status      = "ENABLED"
}

# -----------------------------------------------------------------------------
# Organization Admin Delegation
# -----------------------------------------------------------------------------

resource "aws_guardduty_organization_admin_account" "this" {
  count = var.is_organization_admin && var.admin_account_id != null ? 1 : 0

  admin_account_id = var.admin_account_id
}

# -----------------------------------------------------------------------------
# Organization Configuration
# -----------------------------------------------------------------------------

resource "aws_guardduty_organization_configuration" "this" {
  count = var.is_organization_admin ? 1 : 0

  auto_enable_organization_members = var.auto_enable_members ? "ALL" : "NONE"
  detector_id                      = aws_guardduty_detector.this.id

  datasources {
    s3_logs {
      auto_enable = local.enable_s3_protection
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          auto_enable = local.enable_malware_protection
        }
      }
    }
  }
}

# -----------------------------------------------------------------------------
# Member Accounts
# -----------------------------------------------------------------------------

resource "aws_guardduty_member" "this" {
  for_each = var.member_account_ids

  account_id  = each.key
  email       = each.value
  detector_id = aws_guardduty_detector.this.id
  invite      = true
}

# -----------------------------------------------------------------------------
# EventBridge Rule for SNS Notifications
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  count = var.sns_topic_arn != null ? 1 : 0

  name        = "${var.name}-${var.environment}-guardduty-findings"
  description = "Route GuardDuty findings to SNS"

  event_pattern = jsonencode({
    source      = ["aws.guardduty"]
    detail-type = ["GuardDuty Finding"]
    detail = {
      severity = [
        { numeric = [">=", local.min_severity] }
      ]
    }
  })

  tags = local.tags
}

resource "aws_cloudwatch_event_target" "guardduty_sns" {
  count = var.sns_topic_arn != null ? 1 : 0

  rule      = aws_cloudwatch_event_rule.guardduty_findings[0].name
  target_id = "guardduty-to-sns"
  arn       = var.sns_topic_arn
}
