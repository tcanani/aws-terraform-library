# =============================================================================
# OpenSearch Serverless Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "OpenSearch Serverless collection ID"
  value       = aws_opensearchserverless_collection.this.id
}

output "arn" {
  description = "OpenSearch Serverless collection ARN"
  value       = aws_opensearchserverless_collection.this.arn
}

output "name" {
  description = "OpenSearch Serverless collection name"
  value       = aws_opensearchserverless_collection.this.name
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this OpenSearch Serverless collection"
  value = {
    collection_endpoint = aws_opensearchserverless_collection.this.collection_endpoint
    dashboard_endpoint  = aws_opensearchserverless_collection.this.dashboard_endpoint
    collection_id       = aws_opensearchserverless_collection.this.id
    collection_type     = var.collection_type
  }
}
