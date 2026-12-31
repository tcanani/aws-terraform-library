# =============================================================================
# OpenSearch Serverless Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Encryption Security Policy
# -----------------------------------------------------------------------------

resource "aws_opensearchserverless_security_policy" "encryption" {
  name = "${local.collection_name}-enc"
  type = "encryption"

  policy = jsonencode([
    {
      Rules = [
        {
          ResourceType = "collection"
          Resource     = ["collection/${local.collection_name}"]
        }
      ]
      AWSOwnedKey = !local.use_customer_kms
      KmsARN      = local.kms_key_arn
    }
  ])
}

# -----------------------------------------------------------------------------
# Network Security Policy
# -----------------------------------------------------------------------------

resource "aws_opensearchserverless_security_policy" "network" {
  name = "${local.collection_name}-net"
  type = "network"

  policy = jsonencode([
    { for key, value in {
      Rules = [
        {
          ResourceType = "collection"
          Resource     = ["collection/${local.collection_name}"]
        },
        {
          ResourceType = "dashboard"
          Resource     = ["collection/${local.collection_name}"]
        }
      ]
      AllowFromPublic    = local.network_policy_type == "public"
      SourceVPCEndpoints = local.network_policy_type == "vpc" ? [var.vpc_endpoint_id] : null
    } : key => value if value != null }
  ])

  lifecycle {
    precondition {
      condition     = local.network_policy_type != "vpc" || var.vpc_endpoint_id != null
      error_message = "Private access needs vpc_endpoint_id. It is the default of the standard and enterprise tiers; use network_policy_type = \"public\" to open the collection."
    }
  }
}

# -----------------------------------------------------------------------------
# Data Access Policy (conditional)
# -----------------------------------------------------------------------------

resource "aws_opensearchserverless_access_policy" "data" {
  count = length(var.access_policy_principals) > 0 ? 1 : 0

  name = "${local.collection_name}-data"
  type = "data"

  policy = jsonencode([
    {
      Rules = [
        {
          ResourceType = "collection"
          Resource     = ["collection/${local.collection_name}"]
          Permission   = ["aoss:*"]
        },
        {
          ResourceType = "index"
          Resource     = ["index/${local.collection_name}/*"]
          Permission   = ["aoss:*"]
        }
      ]
      Principal = var.access_policy_principals
    }
  ])
}

# -----------------------------------------------------------------------------
# OpenSearch Serverless Collection
# -----------------------------------------------------------------------------

resource "aws_opensearchserverless_collection" "this" {
  name             = local.collection_name
  type             = var.collection_type
  standby_replicas = local.standby_replicas
  description      = local.description

  tags = merge(local.tags, {
    Name = local.collection_name
  })

  depends_on = [
    aws_opensearchserverless_security_policy.encryption,
    aws_opensearchserverless_security_policy.network,
  ]
}
