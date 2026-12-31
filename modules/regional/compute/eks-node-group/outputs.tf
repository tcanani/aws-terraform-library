# =============================================================================
# EKS Node Group Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "EKS node group ID"
  value       = aws_eks_node_group.this.id
}

output "arn" {
  description = "EKS node group ARN"
  value       = aws_eks_node_group.this.arn
}

output "name" {
  description = "EKS node group name"
  value       = aws_eks_node_group.this.node_group_name
}

# -----------------------------------------------------------------------------
# Additional Outputs
# -----------------------------------------------------------------------------

output "role_arn" {
  description = "IAM role ARN for the node group"
  value       = aws_iam_role.node.arn
}

output "status" {
  description = "EKS node group status"
  value       = aws_eks_node_group.this.status
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this EKS node group"
  value = {
    instance_types  = local.instance_types
    desired_size    = local.desired_size
    min_size        = local.min_size
    max_size        = local.max_size
    disk_size       = local.disk_size
    capacity_type   = local.capacity_type
    ami_type        = local.ami_type
    node_group_name = local.node_group_name
    role_arn        = aws_iam_role.node.arn
    require_imdsv2  = var.require_imdsv2
    imds_hop_limit  = var.require_imdsv2 ? coalesce(var.imds_hop_limit, 1) : null
  }
}
