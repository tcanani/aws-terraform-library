# =============================================================================
# AgentCore Memory Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Data Sources
# -----------------------------------------------------------------------------

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

# -----------------------------------------------------------------------------
# IAM Execution Role (conditional)
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-agentcore-memory-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock-agentcore.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-agentcore-memory-role"
  })
}

resource "aws_iam_role_policy" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-agentcore-memory-policy"
  role = aws_iam_role.this[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockInvokeModel"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream"
        ]
        # An inference profile runs the model in more than one region
        Resource = [
          "arn:aws:bedrock:*::foundation-model/*",
          "arn:aws:bedrock:*:${data.aws_caller_identity.current.account_id}:inference-profile/*"
        ]
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# AgentCore Memory
# -----------------------------------------------------------------------------

resource "aws_bedrockagentcore_memory" "this" {
  name                      = local.memory_name
  description               = local.description
  event_expiry_duration     = local.event_expiry_duration
  memory_execution_role_arn = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
  encryption_key_arn        = var.encryption_key_arn

  tags = merge(local.tags, {
    Name = local.name_prefix
  })

  depends_on = [
    aws_iam_role_policy.this,
  ]
}

# -----------------------------------------------------------------------------
# Memory Strategies
# -----------------------------------------------------------------------------

resource "aws_bedrockagentcore_memory_strategy" "this" {
  for_each = local.resolved_strategies

  name        = "${local.memory_name}_${each.key}"
  memory_id   = aws_bedrockagentcore_memory.this.id
  type        = each.value.type
  description = lookup(each.value, "description", null)

  namespace_templates = each.value.namespaces

  # Where the insights drawn from several episodes go (only for EPISODIC)
  dynamic "reflection_configuration" {
    for_each = each.value.type == "EPISODIC" && lookup(each.value, "reflection_namespaces", null) != null ? [each.value.reflection_namespaces] : []
    content {
      namespace_templates = reflection_configuration.value
    }
  }

  # Custom configuration (only for CUSTOM type)
  dynamic "configuration" {
    for_each = each.value.type == "CUSTOM" && lookup(each.value, "configuration", null) != null ? [each.value.configuration] : []
    content {
      type = configuration.value.type

      dynamic "extraction" {
        for_each = lookup(configuration.value, "extraction", null) != null ? [configuration.value.extraction] : []
        content {
          model_id         = extraction.value.model_id
          append_to_prompt = extraction.value.append_to_prompt
        }
      }

      dynamic "consolidation" {
        for_each = lookup(configuration.value, "consolidation", null) != null ? [configuration.value.consolidation] : []
        content {
          model_id         = consolidation.value.model_id
          append_to_prompt = consolidation.value.append_to_prompt
        }
      }

      dynamic "reflection" {
        for_each = lookup(configuration.value, "reflection", null) != null ? [configuration.value.reflection] : []
        content {
          model_id            = reflection.value.model_id
          append_to_prompt    = reflection.value.append_to_prompt
          namespace_templates = reflection.value.namespaces
        }
      }
    }
  }
}
