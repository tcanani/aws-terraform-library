# =============================================================================
# EventBridge Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Event Bus
# -----------------------------------------------------------------------------

output "id" {
  description = "Event bus name (custom bus name or 'default')"
  value       = local.event_bus_name
}

output "arn" {
  description = "Event bus ARN"
  value       = local.create_custom_bus ? aws_cloudwatch_event_bus.this[0].arn : null
}

output "name" {
  description = "Event bus name"
  value       = local.event_bus_name
}

# -----------------------------------------------------------------------------
# Rules
# -----------------------------------------------------------------------------

output "rule_arns" {
  description = "Map of rule names to their ARNs"
  value       = { for key, rule in aws_cloudwatch_event_rule.this : key => rule.arn }
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this EventBridge setup"
  value = {
    tier                 = var.tier
    create_custom_bus    = local.create_custom_bus
    event_bus_name       = local.event_bus_name
    enable_cross_account = local.enable_cross_account
    rule_count           = length(var.rules)
  }
}
