# =============================================================================
# VPC Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------

output "id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "arn" {
  description = "VPC ARN"
  value       = aws_vpc.this.arn
}

output "name" {
  description = "VPC Name"
  value       = "${local.name_prefix}-vpc"
}

output "cidr_block" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "default_security_group_id" {
  description = "Default security group ID (restricted)"
  value       = aws_default_security_group.this.id
}

output "default_network_acl_id" {
  description = "Default network ACL ID"
  value       = aws_default_network_acl.this.id
}

# -----------------------------------------------------------------------------
# Internet Gateway
# -----------------------------------------------------------------------------

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.this.id
}

output "internet_gateway_arn" {
  description = "Internet Gateway ARN"
  value       = aws_internet_gateway.this.arn
}

# -----------------------------------------------------------------------------
# Availability Zones
# -----------------------------------------------------------------------------

output "azs" {
  description = "List of availability zones used"
  value       = local.azs
}

output "az_count" {
  description = "Number of availability zones"
  value       = length(local.azs)
}

# -----------------------------------------------------------------------------
# Public Subnets
# -----------------------------------------------------------------------------

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "public_subnet_arns" {
  description = "List of public subnet ARNs"
  value       = aws_subnet.public[*].arn
}

output "public_subnet_cidrs" {
  description = "List of public subnet CIDR blocks"
  value       = aws_subnet.public[*].cidr_block
}

output "public_subnet_ids_by_az" {
  description = "Map of AZ to public subnet ID"
  value       = { for i, az in local.azs : az => aws_subnet.public[i].id }
}

# -----------------------------------------------------------------------------
# Private Subnets
# -----------------------------------------------------------------------------

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "private_subnet_arns" {
  description = "List of private subnet ARNs"
  value       = aws_subnet.private[*].arn
}

output "private_subnet_cidrs" {
  description = "List of private subnet CIDR blocks"
  value       = aws_subnet.private[*].cidr_block
}

output "private_subnet_ids_by_az" {
  description = "Map of AZ to private subnet ID"
  value       = { for i, az in local.azs : az => aws_subnet.private[i].id }
}

# -----------------------------------------------------------------------------
# Data Subnets
# -----------------------------------------------------------------------------

output "data_subnet_ids" {
  description = "List of data subnet IDs"
  value       = aws_subnet.data[*].id
}

output "data_subnet_arns" {
  description = "List of data subnet ARNs"
  value       = aws_subnet.data[*].arn
}

output "data_subnet_cidrs" {
  description = "List of data subnet CIDR blocks"
  value       = aws_subnet.data[*].cidr_block
}

output "data_subnet_ids_by_az" {
  description = "Map of AZ to data subnet ID"
  value       = var.create_data_subnets ? { for i, az in local.azs : az => aws_subnet.data[i].id } : {}
}

# -----------------------------------------------------------------------------
# Route Tables
# -----------------------------------------------------------------------------

output "public_route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.public.id
}

output "private_route_table_ids" {
  description = "List of private route table IDs (one per AZ)"
  value       = aws_route_table.private[*].id
}

output "private_route_table_ids_by_az" {
  description = "Map of AZ to private route table ID"
  value       = { for i, az in local.azs : az => aws_route_table.private[i].id }
}

output "data_route_table_ids" {
  description = "List of data route table IDs (one per AZ)"
  value       = aws_route_table.data[*].id
}

output "data_route_table_ids_by_az" {
  description = "Map of AZ to data route table ID"
  value       = var.create_data_subnets ? { for i, az in local.azs : az => aws_route_table.data[i].id } : {}
}

# -----------------------------------------------------------------------------
# Flow Logs
# -----------------------------------------------------------------------------

output "flow_logs_enabled" {
  description = "Whether VPC flow logs are enabled"
  value       = local.enable_flow_logs
}

output "flow_logs_cloudwatch_log_group_arn" {
  description = "CloudWatch Log Group ARN for flow logs"
  value       = local.flow_logs_to_cloudwatch ? aws_cloudwatch_log_group.flow_logs[0].arn : null
}

output "flow_logs_cloudwatch_log_group_name" {
  description = "CloudWatch Log Group name for flow logs"
  value       = local.flow_logs_to_cloudwatch ? aws_cloudwatch_log_group.flow_logs[0].name : null
}

output "flow_logs_iam_role_arn" {
  description = "IAM role ARN for flow logs"
  value       = local.flow_logs_to_cloudwatch ? aws_iam_role.flow_logs[0].arn : null
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this VPC"
  value = {
    tier                     = var.tier
    az_count                 = length(local.azs)
    azs                      = local.azs
    enable_flow_logs         = local.enable_flow_logs
    flow_logs_destination    = local.flow_logs_destination
    flow_logs_retention_days = local.flow_logs_retention_days
    create_data_subnets      = var.create_data_subnets
  }
}
