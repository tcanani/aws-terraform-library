# =============================================================================
# AgentCore Memory Module - Locals (Tier Resolution)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      event_expiry_duration = 30
      strategies = {
        semantic = {
          type        = "SEMANTIC"
          description = "Factual knowledge extraction"
          namespaces  = ["default"]
        }
      }
    }
    starter = {
      event_expiry_duration = 30
      strategies = {
        semantic = {
          type        = "SEMANTIC"
          description = "Factual knowledge extraction"
          namespaces  = ["default"]
        }
        summarization = {
          type        = "SUMMARIZATION"
          description = "Session summaries"
          namespaces  = ["{sessionId}"]
        }
      }
    }
    standard = {
      event_expiry_duration = 90
      strategies = {
        semantic = {
          type        = "SEMANTIC"
          description = "Factual knowledge extraction"
          namespaces  = ["default"]
        }
        summarization = {
          type        = "SUMMARIZATION"
          description = "Session summaries"
          namespaces  = ["{sessionId}"]
        }
        user_preference = {
          type        = "USER_PREFERENCE"
          description = "User preferences and styles"
          namespaces  = ["{actorId}"]
        }
      }
    }
    enterprise = {
      event_expiry_duration = 365
      strategies = {
        semantic = {
          type        = "SEMANTIC"
          description = "Factual knowledge extraction"
          namespaces  = ["default"]
        }
        summarization = {
          type        = "SUMMARIZATION"
          description = "Session summaries"
          namespaces  = ["{sessionId}"]
        }
        user_preference = {
          type        = "USER_PREFERENCE"
          description = "User preferences and styles"
          namespaces  = ["{actorId}"]
        }
      }
    }
  }

  defaults = {
    event_expiry_duration = 30
    strategies = {
      semantic = {
        type        = "SEMANTIC"
        description = "Factual knowledge extraction"
        namespaces  = ["default"]
      }
    }
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  event_expiry_duration = coalesce(var.event_expiry_duration, local.tier_config.event_expiry_duration)

  # Strategies: use user-provided when set, otherwise tier defaults.
  # A conditional cannot be used here: the tier defaults and the variable have
  # different types, and Terraform rejects the expression.
  resolved_strategies = merge(
    var.strategies,
    { for key, strategy in local.tier_config.strategies : key => strategy if length(var.strategies) == 0 }
  )

  # IAM: create execution role if not provided
  create_role = var.execution_role_arn == null

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  memory_name = replace(local.name_prefix, "-", "_")

  description = coalesce(
    var.description,
    "AgentCore memory for ${local.name_prefix}"
  )

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "agentcore-memory"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
