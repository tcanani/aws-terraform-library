# =============================================================================
# DynamoDB Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "DynamoDB table ID"
  value       = aws_dynamodb_table.this.id
}

output "arn" {
  description = "DynamoDB table ARN"
  value       = aws_dynamodb_table.this.arn
}

output "name" {
  description = "DynamoDB table name"
  value       = aws_dynamodb_table.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this DynamoDB table"
  value = {
    hash_key     = aws_dynamodb_table.this.hash_key
    range_key    = aws_dynamodb_table.this.range_key
    billing_mode = local.billing_mode
    stream_arn   = var.stream_enabled ? aws_dynamodb_table.this.stream_arn : null
  }
}
