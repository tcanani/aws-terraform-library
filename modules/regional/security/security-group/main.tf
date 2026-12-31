# =============================================================================
# Security Group Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Security Group
# -----------------------------------------------------------------------------

resource "aws_security_group" "this" {
  name        = local.sg_name
  description = local.description
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = local.sg_name
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Ingress Rules
# -----------------------------------------------------------------------------

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = { for idx, rule in local.all_ingress_rules : idx => rule }

  security_group_id = aws_security_group.this.id

  description = each.value.description != "" ? each.value.description : null
  from_port   = each.value.protocol == "-1" ? null : each.value.from_port
  to_port     = each.value.protocol == "-1" ? null : each.value.to_port
  ip_protocol = each.value.protocol

  # CIDR blocks (mutually exclusive with source SG and self)
  cidr_ipv4 = length(each.value.cidr_blocks) > 0 ? each.value.cidr_blocks[0] : null
  cidr_ipv6 = length(each.value.cidr_blocks) == 0 && length(each.value.ipv6_cidr_blocks) > 0 ? each.value.ipv6_cidr_blocks[0] : null

  # Source security group
  referenced_security_group_id = each.value.self ? aws_security_group.this.id : each.value.source_sg_id

  tags = local.tags
}

# Additional rules for multiple CIDRs (if more than one CIDR is provided)
resource "aws_vpc_security_group_ingress_rule" "additional_cidrs" {
  for_each = {
    for item in flatten([
      for idx, rule in local.all_ingress_rules : [
        for cidr_idx, cidr in concat(rule.cidr_blocks, rule.ipv6_cidr_blocks) : {
          key  = "${idx}-cidr-${cidr_idx}"
          rule = rule
          cidr = cidr
        } if cidr_idx > 0
      ]
    ]) : item.key => item
  }

  security_group_id = aws_security_group.this.id

  description = each.value.rule.description != "" ? each.value.rule.description : null
  from_port   = each.value.rule.protocol == "-1" ? null : each.value.rule.from_port
  to_port     = each.value.rule.protocol == "-1" ? null : each.value.rule.to_port
  ip_protocol = each.value.rule.protocol
  cidr_ipv4   = strcontains(each.value.cidr, ":") ? null : each.value.cidr
  cidr_ipv6   = strcontains(each.value.cidr, ":") ? each.value.cidr : null

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Egress Rules
# -----------------------------------------------------------------------------

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = { for idx, rule in local.all_egress_rules : idx => rule }

  security_group_id = aws_security_group.this.id

  description = each.value.description != "" ? each.value.description : null
  from_port   = each.value.protocol == "-1" ? null : each.value.from_port
  to_port     = each.value.protocol == "-1" ? null : each.value.to_port
  ip_protocol = each.value.protocol

  # CIDR blocks
  cidr_ipv4 = length(each.value.cidr_blocks) > 0 ? each.value.cidr_blocks[0] : null
  cidr_ipv6 = length(each.value.cidr_blocks) == 0 && length(each.value.ipv6_cidr_blocks) > 0 ? each.value.ipv6_cidr_blocks[0] : null

  # Destination security group
  referenced_security_group_id = each.value.dest_sg_id

  tags = local.tags
}

# Additional egress rules for multiple CIDRs
resource "aws_vpc_security_group_egress_rule" "additional_cidrs" {
  for_each = {
    for item in flatten([
      for idx, rule in local.all_egress_rules : [
        for cidr_idx, cidr in concat(rule.cidr_blocks, rule.ipv6_cidr_blocks) : {
          key  = "${idx}-cidr-${cidr_idx}"
          rule = rule
          cidr = cidr
        } if cidr_idx > 0
      ]
    ]) : item.key => item
  }

  security_group_id = aws_security_group.this.id

  description = each.value.rule.description != "" ? each.value.rule.description : null
  from_port   = each.value.rule.protocol == "-1" ? null : each.value.rule.from_port
  to_port     = each.value.rule.protocol == "-1" ? null : each.value.rule.to_port
  ip_protocol = each.value.rule.protocol
  cidr_ipv4   = strcontains(each.value.cidr, ":") ? null : each.value.cidr
  cidr_ipv6   = strcontains(each.value.cidr, ":") ? each.value.cidr : null

  tags = local.tags
}
