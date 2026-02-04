# =============================================================================
# Secrets Manager Replication Module - Main
# =============================================================================
# Adds replica regions to existing Secrets Manager secrets.
#
# Note: Secrets Manager natively supports multi-region replication.
# This module uses aws_secretsmanager_secret_replica to add replicas
# to existing secrets created by the secrets-manager module.
# =============================================================================

# -----------------------------------------------------------------------------
# Secret Replicas
# -----------------------------------------------------------------------------

resource "aws_secretsmanager_secret_replica" "this" {
  for_each = local.replications

  secret_id  = each.value.secret_id
  region     = each.value.region
  kms_key_id = each.value.kms_key_id
}
