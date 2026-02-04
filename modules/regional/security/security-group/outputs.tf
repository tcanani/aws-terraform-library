# =============================================================================
# Security Group Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Security group ID"
  value       = aws_security_group.this.id
}

output "arn" {
  description = "Security group ARN"
  value       = aws_security_group.this.arn
}

output "name" {
  description = "Security group name"
  value       = aws_security_group.this.name
}

# -----------------------------------------------------------------------------
# Additional Outputs
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID where security group was created"
  value       = aws_security_group.this.vpc_id
}

output "owner_id" {
  description = "Owner ID (AWS account ID)"
  value       = aws_security_group.this.owner_id
}

output "description" {
  description = "Security group description"
  value       = aws_security_group.this.description
}

output "type" {
  description = "Security group type (preset used)"
  value       = var.type
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this security group"
  value = {
    tier             = var.tier
    type             = var.type
    allow_all_egress = local.allow_all_egress
    ingress_count    = length(local.all_ingress_rules)
    egress_count     = length(local.all_egress_rules)
  }
}
