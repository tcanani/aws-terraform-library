# =============================================================================
# VPC Endpoints Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Security group ID for interface endpoints"
  value       = length(local.interface_endpoints) > 0 ? aws_security_group.endpoints[0].id : ""
}

output "arn" {
  description = "Not applicable for VPC endpoints (multiple resources)"
  value       = ""
}

output "name" {
  description = "Name prefix used for endpoints"
  value       = local.name_prefix
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for VPC endpoints"
  value = {
    gateway_endpoint_ids = {
      for key, ep in aws_vpc_endpoint.gateway : key => ep.id
    }
    interface_endpoint_ids = {
      for key, ep in aws_vpc_endpoint.interface : key => ep.id
    }
    gateway_route_table_ids = distinct(flatten([for ep in aws_vpc_endpoint.gateway : tolist(ep.route_table_ids)]))
  }
}
