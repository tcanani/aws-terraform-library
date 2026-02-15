# =============================================================================
# Config Rules Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Configuration recorder ID"
  value       = aws_config_configuration_recorder.this.id
}

output "arn" {
  description = "Configuration recorder ARN (not available, returns empty string)"
  value       = ""
}

output "name" {
  description = "Configuration recorder name"
  value       = aws_config_configuration_recorder.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for AWS Config"
  value = {
    delivery_channel_id = aws_config_delivery_channel.this.id
    rule_arns = merge(
      { for k, v in aws_config_config_rule.this : k => v.arn },
      { for k, v in aws_config_organization_managed_rule.this : k => v.arn },
    )
    s3_bucket_name     = local.resolved_bucket_name
    iam_role_arn       = local.iam_role_arn
    delivery_frequency = local.delivery_frequency
    tier               = var.tier
  }
}
