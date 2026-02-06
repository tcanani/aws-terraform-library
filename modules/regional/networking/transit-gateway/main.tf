# =============================================================================
# Transit Gateway Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Transit Gateway
# -----------------------------------------------------------------------------

resource "aws_ec2_transit_gateway" "this" {
  description = "Transit Gateway for ${local.name_prefix}"

  amazon_side_asn                 = var.amazon_side_asn
  auto_accept_shared_attachments  = local.auto_accept_shared_attachments ? "enable" : "disable"
  dns_support                     = local.dns_support ? "enable" : "disable"
  vpn_ecmp_support                = var.vpn_ecmp_support ? "enable" : "disable"
  default_route_table_association = var.default_route_table_association
  default_route_table_propagation = var.default_route_table_propagation

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-tgw"
  })
}

# -----------------------------------------------------------------------------
# VPC Attachments
# -----------------------------------------------------------------------------

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = var.vpc_attachments

  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = each.value.vpc_id
  subnet_ids         = each.value.subnet_ids

  appliance_mode_support                          = each.value.appliance_mode_support ? "enable" : "disable"
  dns_support                                     = each.value.dns_support ? "enable" : "disable"
  transit_gateway_default_route_table_association = each.value.transit_gateway_default_route_table_association
  transit_gateway_default_route_table_propagation = each.value.transit_gateway_default_route_table_propagation

  tags = merge(local.tags, each.value.tags, {
    Name = "${local.name_prefix}-tgw-attach-${each.key}"
  })
}

# -----------------------------------------------------------------------------
# RAM Resource Share (Cross-Account Sharing)
# -----------------------------------------------------------------------------

resource "aws_ram_resource_share" "this" {
  count = local.enable_ram_sharing ? 1 : 0

  name                      = "${local.name_prefix}-tgw-share"
  allow_external_principals = var.ram_allow_external_principals

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-tgw-share"
  })
}

resource "aws_ram_resource_association" "this" {
  count = local.enable_ram_sharing ? 1 : 0

  resource_arn       = aws_ec2_transit_gateway.this.arn
  resource_share_arn = aws_ram_resource_share.this[0].arn
}

resource "aws_ram_principal_association" "this" {
  for_each = local.enable_ram_sharing ? toset(var.ram_principals) : toset([])

  principal          = each.value
  resource_share_arn = aws_ram_resource_share.this[0].arn
}
