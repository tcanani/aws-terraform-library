# =============================================================================
# Route 53 Failover Module - Outputs
# =============================================================================

output "id" {
  description = "Hosted zone ID"
  value       = local.zone_id
}

output "arn" {
  description = "Hosted zone ARN"
  value       = var.create_hosted_zone ? aws_route53_zone.this[0].arn : null
}

output "name" {
  description = "Domain name"
  value       = var.domain_name
}

output "name_servers" {
  description = "Name servers for the hosted zone"
  value       = var.create_hosted_zone ? aws_route53_zone.this[0].name_servers : null
}

output "primary_health_check_id" {
  description = "Primary health check ID"
  value       = aws_route53_health_check.primary.id
}

output "secondary_health_check_id" {
  description = "Secondary health check ID"
  value       = aws_route53_health_check.secondary.id
}

output "primary_record_fqdn" {
  description = "Primary failover record FQDN"
  value       = aws_route53_record.primary.fqdn
}

output "config" {
  description = "Resolved configuration for this failover setup"
  value = {
    tier                  = var.tier
    domain_name           = var.domain_name
    record_name           = var.primary_record_name
    health_check_type     = var.health_check_type
    health_check_interval = local.health_check_interval
    failure_threshold     = local.health_check_failure_threshold
    additional_records    = length(var.additional_failover_records)
  }
}
