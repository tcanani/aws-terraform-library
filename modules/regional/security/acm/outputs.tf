# =============================================================================
# ACM Certificate Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Certificate
# -----------------------------------------------------------------------------

output "id" {
  description = "Certificate ID"
  value       = aws_acm_certificate.this.id
}

output "arn" {
  description = "Certificate ARN"
  value       = aws_acm_certificate.this.arn
}

output "name" {
  description = "Certificate domain name"
  value       = aws_acm_certificate.this.domain_name
}

output "certificate_arn" {
  description = "Certificate ARN (alias)"
  value       = aws_acm_certificate.this.arn
}

output "domain_name" {
  description = "Primary domain name"
  value       = aws_acm_certificate.this.domain_name
}

output "subject_alternative_names" {
  description = "Subject alternative names"
  value       = aws_acm_certificate.this.subject_alternative_names
}

# -----------------------------------------------------------------------------
# Validation
# -----------------------------------------------------------------------------

output "status" {
  description = "Certificate status"
  value       = aws_acm_certificate.this.status
}

output "domain_validation_options" {
  description = "Domain validation options (for manual DNS setup)"
  value       = aws_acm_certificate.this.domain_validation_options
}

output "validation_record_fqdns" {
  description = "FQDNs of validation records (if created)"
  value       = local.validate_dns ? [for record in aws_route53_record.validation : record.fqdn] : []
}

output "validated_arn" {
  description = "Validated certificate ARN (only available after validation completes)"
  value       = var.wait_for_validation ? aws_acm_certificate_validation.this[0].certificate_arn : aws_acm_certificate.this.arn
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this certificate"
  value = {
    tier                         = var.tier
    domain_name                  = var.domain_name
    wildcard_enabled             = var.wildcard
    validation_method            = var.validation_method
    transparency_logging_enabled = var.transparency_logging_enabled
    wait_for_validation          = var.wait_for_validation
    dns_validation_enabled       = local.validate_dns
  }
}
