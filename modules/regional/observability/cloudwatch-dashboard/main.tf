# =============================================================================
# CloudWatch Dashboard Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# CloudWatch Dashboard
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_dashboard" "this" {
  dashboard_name = local.dashboard_name

  dashboard_body = jsonencode({
    widgets        = local.all_widgets
    periodOverride = var.period_override
  })
}
