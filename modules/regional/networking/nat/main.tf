# =============================================================================
# NAT Gateway Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Elastic IPs for NAT Gateways
# -----------------------------------------------------------------------------

resource "aws_eip" "nat" {
  count = local.nat_count

  domain = "vpc"

  tags = merge(local.tags, {
    Name = local.nat_count > 1 ? "${local.name_prefix}-nat-eip-${count.index + 1}" : "${local.name_prefix}-nat-eip"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# NAT Gateways
# -----------------------------------------------------------------------------

resource "aws_nat_gateway" "this" {
  count = local.nat_count

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = var.public_subnet_ids[count.index]

  tags = merge(local.tags, {
    Name = local.nat_count > 1 ? "${local.name_prefix}-nat-${count.index + 1}" : "${local.name_prefix}-nat"
  })

  depends_on = [aws_eip.nat]

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Routes for Private Subnets
# -----------------------------------------------------------------------------

resource "aws_route" "private_nat" {
  for_each = var.enabled && local.nat_count > 0 ? local.private_rt_to_nat : {}

  route_table_id         = each.value.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.value.nat_index].id
}

# -----------------------------------------------------------------------------
# Routes for Data Subnets (optional)
# -----------------------------------------------------------------------------

resource "aws_route" "data_nat" {
  for_each = var.enabled && local.nat_count > 0 && var.enable_data_subnet_nat ? local.data_rt_to_nat : {}

  route_table_id         = each.value.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.value.nat_index].id
}
