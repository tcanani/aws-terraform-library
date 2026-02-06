# =============================================================================
# Route 53 Zones Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "First public zone ID, or first private zone ID if no public zones"
  value = (
    local.first_public_zone_key != null
    ? aws_route53_zone.public[local.first_public_zone_key].zone_id
    : (
      local.first_private_zone_key != null
      ? aws_route53_zone.private[local.first_private_zone_key].zone_id
      : null
    )
  )
}

output "arn" {
  description = "First public zone ARN, or first private zone ARN if no public zones"
  value = (
    local.first_public_zone_key != null
    ? aws_route53_zone.public[local.first_public_zone_key].arn
    : (
      local.first_private_zone_key != null
      ? aws_route53_zone.private[local.first_private_zone_key].arn
      : null
    )
  )
}

output "name" {
  description = "First public zone name, or first private zone name if no public zones"
  value = (
    local.first_public_zone_key != null
    ? aws_route53_zone.public[local.first_public_zone_key].name
    : (
      local.first_private_zone_key != null
      ? aws_route53_zone.private[local.first_private_zone_key].name
      : null
    )
  )
}

# -----------------------------------------------------------------------------
# Public Zone Outputs
# -----------------------------------------------------------------------------

output "public_zone_ids" {
  description = "Map of domain name to public hosted zone ID"
  value       = { for k, v in aws_route53_zone.public : k => v.zone_id }
}

output "public_zone_name_servers" {
  description = "Map of domain name to public hosted zone name servers"
  value       = { for k, v in aws_route53_zone.public : k => v.name_servers }
}

# -----------------------------------------------------------------------------
# Private Zone Outputs
# -----------------------------------------------------------------------------

output "private_zone_ids" {
  description = "Map of domain name to private hosted zone ID"
  value       = { for k, v in aws_route53_zone.private : k => v.zone_id }
}

# -----------------------------------------------------------------------------
# Config Output
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this module"
  value = {
    tier                     = var.tier
    enable_query_logging     = local.enable_query_logging
    query_log_retention_days = local.query_log_retention_days
    public_zone_count        = length(var.public_zones)
    private_zone_count       = length(var.private_zones)
  }
}
