# =============================================================================
# Security Hub Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Security Hub account ID"
  value       = aws_securityhub_account.this.id
}

output "arn" {
  description = "Security Hub ARN"
  value       = aws_securityhub_account.this.arn
}

output "name" {
  description = "Security Hub name"
  value       = "${local.name_prefix}-security-hub"
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for Security Hub"
  value = {
    standards_subscriptions    = { for k, v in aws_securityhub_standards_subscription.this : k => v.standards_arn }
    finding_aggregator_enabled = local.enable_finding_aggregator
    organization_admin_enabled = var.enable_organization_admin
    tier                       = var.tier
  }
}
