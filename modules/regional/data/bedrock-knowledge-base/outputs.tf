# =============================================================================
# Bedrock Knowledge Base Module - Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Standard Outputs
# -----------------------------------------------------------------------------

output "id" {
  description = "Bedrock Knowledge Base ID"
  value       = aws_bedrockagent_knowledge_base.this.id
}

output "arn" {
  description = "Bedrock Knowledge Base ARN"
  value       = aws_bedrockagent_knowledge_base.this.arn
}

output "name" {
  description = "Bedrock Knowledge Base name"
  value       = aws_bedrockagent_knowledge_base.this.name
}

output "role_arn" {
  description = "Role used by the knowledge base. With OpenSearch Serverless, add it to the data access policy of the collection"
  value       = local.role_arn
}

# -----------------------------------------------------------------------------
# Configuration Summary
# -----------------------------------------------------------------------------

output "config" {
  description = "Resolved configuration for this Bedrock Knowledge Base"
  value = {
    knowledge_base_id  = aws_bedrockagent_knowledge_base.this.id
    data_source_id     = aws_bedrockagent_data_source.this.data_source_id
    role_arn           = local.role_arn
    embedding_model_id = local.embedding_model_id
    vector_store       = var.vector_store
    collection_arn     = var.collection_arn
    vector_index_arn   = local.use_s3_vectors ? aws_s3vectors_index.this[0].index_arn : null
  }
}
