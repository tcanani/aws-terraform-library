# =============================================================================
# Cognito Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Cognito User Pool ID"
  value       = aws_cognito_user_pool.this.id
}

output "arn" {
  description = "Cognito User Pool ARN"
  value       = aws_cognito_user_pool.this.arn
}

output "name" {
  description = "Cognito User Pool name"
  value       = aws_cognito_user_pool.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this Cognito User Pool"
  sensitive   = true
  value = {
    user_pool_id  = aws_cognito_user_pool.this.id
    client_id     = aws_cognito_user_pool_client.this.id
    client_secret = aws_cognito_user_pool_client.this.client_secret
    domain        = var.domain_prefix != null ? aws_cognito_user_pool_domain.this[0].domain : null
    endpoint      = aws_cognito_user_pool.this.endpoint
  }
}
