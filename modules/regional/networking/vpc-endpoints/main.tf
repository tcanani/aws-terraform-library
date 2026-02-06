# =============================================================================
# VPC Endpoints Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Security Group for Interface Endpoints
# -----------------------------------------------------------------------------

resource "aws_security_group" "endpoints" {
  count = length(local.interface_endpoints) > 0 ? 1 : 0

  name        = "${local.name_prefix}-vpc-endpoints-sg"
  description = "Security group for VPC interface endpoints"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.this[0].cidr_block]
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-vpc-endpoints-sg"
  })
}

data "aws_vpc" "this" {
  count = length(local.interface_endpoints) > 0 ? 1 : 0

  id = var.vpc_id
}

# -----------------------------------------------------------------------------
# Gateway Endpoints (S3, DynamoDB)
# -----------------------------------------------------------------------------

resource "aws_vpc_endpoint" "gateway" {
  for_each = local.gateway_endpoint_services

  vpc_id            = var.vpc_id
  service_name      = each.value
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.route_table_ids

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-${each.key}-endpoint"
  })
}

# -----------------------------------------------------------------------------
# Interface Endpoints
# -----------------------------------------------------------------------------

resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoint_services

  vpc_id              = var.vpc_id
  service_name        = each.value
  vpc_endpoint_type   = "Interface"
  subnet_ids          = var.subnet_ids
  security_group_ids  = [aws_security_group.endpoints[0].id]
  private_dns_enabled = var.private_dns_enabled

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-${each.key}-endpoint"
  })
}
