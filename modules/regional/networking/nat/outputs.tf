# =============================================================================
# NAT Gateway Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# NAT Gateways
# -----------------------------------------------------------------------------

output "ids" {
  description = "List of NAT Gateway IDs"
  value       = aws_nat_gateway.this[*].id
}

output "id" {
  description = "NAT Gateway ID (first one, for single NAT setups)"
  value       = length(aws_nat_gateway.this) > 0 ? aws_nat_gateway.this[0].id : null
}

output "arns" {
  description = "List of NAT Gateway ARNs"
  value       = [for nat in aws_nat_gateway.this : "arn:aws:ec2:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:natgateway/${nat.id}"]
}

output "arn" {
  description = "NAT Gateway ARN (first one, for single NAT setups)"
  value       = length(aws_nat_gateway.this) > 0 ? "arn:aws:ec2:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:natgateway/${aws_nat_gateway.this[0].id}" : null
}

output "name" {
  description = "NAT Gateway name prefix"
  value       = "${local.name_prefix}-nat"
}

# -----------------------------------------------------------------------------
# Elastic IPs
# -----------------------------------------------------------------------------

output "eip_ids" {
  description = "List of Elastic IP allocation IDs"
  value       = aws_eip.nat[*].id
}

output "eip_public_ips" {
  description = "List of Elastic IP public addresses"
  value       = aws_eip.nat[*].public_ip
}

output "public_ips" {
  description = "List of NAT Gateway public IPs (alias for eip_public_ips)"
  value       = aws_eip.nat[*].public_ip
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for NAT Gateways"
  value = {
    tier                   = var.tier
    strategy               = local.strategy
    nat_count              = local.nat_count
    enabled                = var.enabled
    enable_data_subnet_nat = var.enable_data_subnet_nat
  }
}

output "nat_count" {
  description = "Number of NAT Gateways created"
  value       = local.nat_count
}

output "strategy" {
  description = "NAT Gateway strategy used"
  value       = local.strategy
}

# -----------------------------------------------------------------------------
# Data Sources (for ARN construction)
# -----------------------------------------------------------------------------

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}
