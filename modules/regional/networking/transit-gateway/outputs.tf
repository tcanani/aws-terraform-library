# =============================================================================
# Transit Gateway Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Transit Gateway ID"
  value       = aws_ec2_transit_gateway.this.id
}

output "arn" {
  description = "Transit Gateway ARN"
  value       = aws_ec2_transit_gateway.this.arn
}

output "name" {
  description = "Transit Gateway name"
  value       = "${local.name_prefix}-tgw"
}

# -----------------------------------------------------------------------------
# Transit Gateway Details
# -----------------------------------------------------------------------------

output "owner_id" {
  description = "Transit Gateway owner account ID"
  value       = aws_ec2_transit_gateway.this.owner_id
}

output "association_default_route_table_id" {
  description = "Default association route table ID"
  value       = aws_ec2_transit_gateway.this.association_default_route_table_id
}

output "propagation_default_route_table_id" {
  description = "Default propagation route table ID"
  value       = aws_ec2_transit_gateway.this.propagation_default_route_table_id
}

# -----------------------------------------------------------------------------
# VPC Attachments
# -----------------------------------------------------------------------------

output "vpc_attachment_ids" {
  description = "Map of VPC attachment keys to attachment IDs"
  value       = { for k, v in aws_ec2_transit_gateway_vpc_attachment.this : k => v.id }
}

# -----------------------------------------------------------------------------
# RAM Share
# -----------------------------------------------------------------------------

output "ram_resource_share_arn" {
  description = "RAM resource share ARN (null if RAM sharing disabled)"
  value       = local.enable_ram_sharing ? aws_ram_resource_share.this[0].arn : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this Transit Gateway"
  value = {
    tier                               = var.tier
    amazon_side_asn                    = var.amazon_side_asn
    auto_accept_shared_attachments     = local.auto_accept_shared_attachments
    dns_support                        = local.dns_support
    vpn_ecmp_support                   = var.vpn_ecmp_support
    default_route_table_association    = var.default_route_table_association
    default_route_table_propagation    = var.default_route_table_propagation
    enable_ram_sharing                 = local.enable_ram_sharing
    vpc_attachment_ids                 = { for k, v in aws_ec2_transit_gateway_vpc_attachment.this : k => v.id }
    association_default_route_table_id = aws_ec2_transit_gateway.this.association_default_route_table_id
    propagation_default_route_table_id = aws_ec2_transit_gateway.this.propagation_default_route_table_id
  }
}
