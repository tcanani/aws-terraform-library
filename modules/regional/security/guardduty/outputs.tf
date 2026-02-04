# =============================================================================
# GuardDuty Module - Outputs
# =============================================================================

output "id" {
  description = "GuardDuty detector ID"
  value       = aws_guardduty_detector.this.id
}

output "arn" {
  description = "GuardDuty detector ARN"
  value       = aws_guardduty_detector.this.arn
}

output "name" {
  description = "GuardDuty detector name"
  value       = "${var.name}-${var.environment}-guardduty"
}

output "account_id" {
  description = "AWS account ID where GuardDuty is enabled"
  value       = aws_guardduty_detector.this.account_id
}

output "config" {
  description = "Resolved configuration for this GuardDuty detector"
  value = {
    tier                         = var.tier
    s3_protection                = local.enable_s3_protection
    malware_protection           = local.enable_malware_protection
    runtime_monitoring           = local.enable_runtime_monitoring
    lambda_protection            = local.enable_lambda_protection
    finding_publishing_frequency = local.finding_publishing_frequency
    is_organization_admin        = var.is_organization_admin
    member_count                 = length(var.member_account_ids)
  }
}
