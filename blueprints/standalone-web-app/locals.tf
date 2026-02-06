# =============================================================================
# Standalone Web App Blueprint - Locals
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Blueprint   = "standalone-web-app"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)

  # ---------------------------------------------------------------------------
  # Alarm Actions
  # ---------------------------------------------------------------------------
  alarm_sns_arn = var.create_alarm_sns_topic ? module.alarm_sns_topic[0].arn : var.alarm_sns_topic_arn
  alarm_actions = local.alarm_sns_arn != null ? [local.alarm_sns_arn] : []
}
