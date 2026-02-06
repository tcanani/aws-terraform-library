# =============================================================================
# ECR Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "ECR repository ID"
  value       = aws_ecr_repository.this.registry_id
}

output "arn" {
  description = "ECR repository ARN"
  value       = aws_ecr_repository.this.arn
}

output "name" {
  description = "ECR repository name"
  value       = aws_ecr_repository.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this ECR repository"
  value = {
    repository_url = aws_ecr_repository.this.repository_url
    registry_id    = aws_ecr_repository.this.registry_id
  }
}
