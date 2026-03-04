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
    collection_arn     = var.collection_arn
  }
}
