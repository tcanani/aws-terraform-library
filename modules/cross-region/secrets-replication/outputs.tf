# =============================================================================
# Secrets Manager Replication Module - Outputs
# =============================================================================

output "id" {
  description = "Module identifier"
  value       = "${var.name}-${var.environment}-secrets-replication"
}

output "arn" {
  description = "Not applicable - returns null"
  value       = null
}

output "name" {
  description = "Module name"
  value       = "${var.name}-${var.environment}-secrets-replication"
}

output "replicated_secrets" {
  description = "Map of replicated secret+region combinations"
  value = {
    for key, replica in aws_secretsmanager_secret_replica.this : key => {
      secret_id = replica.secret_id
      region    = replica.region
      status    = replica.status
    }
  }
}

output "config" {
  description = "Resolved configuration for this replication"
  value = {
    tier          = var.tier
    secret_count  = length(var.secret_ids)
    region_count  = length(var.replica_regions)
    replica_count = length(local.replications)
  }
}
