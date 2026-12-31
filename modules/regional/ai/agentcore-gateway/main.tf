# =============================================================================
# AgentCore Gateway Module - Main Resources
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

  name = "${local.name_prefix}-agentcore-gw-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock-agentcore.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-agentcore-gw-role"
  })
}

resource "aws_iam_role_policy" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-agentcore-gw-policy"
  role = aws_iam_role.this[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      # Lambda invoke for Lambda targets
      length(local.target_lambda_arns) > 0 ? [
        {
          Sid    = "LambdaInvoke"
          Effect = "Allow"
          Action = [
            "lambda:InvokeFunction"
          ]
          Resource = local.target_lambda_arns
        }
      ] : [],
      # Secrets Manager access for MCP server auth
      [
        {
          Sid    = "SecretsManagerAccess"
          Effect = "Allow"
          Action = [
            "secretsmanager:GetSecretValue"
          ]
          Resource = "arn:aws:secretsmanager:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:secret:*"
        }
      ]
    )
  })
}

# -----------------------------------------------------------------------------
# AgentCore Gateway
# -----------------------------------------------------------------------------

resource "aws_bedrockagentcore_gateway" "this" {
  name            = local.gateway_name
  description     = local.description
  role_arn        = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn
  protocol_type   = "MCP"
  authorizer_type = local.authorizer_type
  kms_key_arn     = var.kms_key_arn

  # JWT auth (required for CUSTOM_JWT)
  dynamic "authorizer_configuration" {
    for_each = local.authorizer_type == "CUSTOM_JWT" ? [1] : []
    content {
      custom_jwt_authorizer {
        discovery_url    = var.jwt_discovery_url
        allowed_audience = var.jwt_allowed_audience
      }
    }
  }

  # Lambda interceptors (conditional)
  dynamic "interceptor_configuration" {
    for_each = local.resolved_interceptors
    content {
      interception_points = interceptor_configuration.value.interception_points

      interceptor {
        lambda {
          arn = interceptor_configuration.value.lambda_arn
        }
      }
    }
  }

  tags = merge(local.tags, {
    Name = local.name_prefix
  })

  depends_on = [
    aws_iam_role_policy.this,
  ]
}

# -----------------------------------------------------------------------------
# Gateway Targets
# -----------------------------------------------------------------------------

resource "aws_bedrockagentcore_gateway_target" "this" {
  for_each = var.targets

  name               = each.key
  gateway_identifier = aws_bedrockagentcore_gateway.this.gateway_id
  description        = each.value.description

  target_configuration {
    mcp {
      # Lambda target
      dynamic "lambda" {
        for_each = each.value.target_type == "lambda" ? [1] : []
        content {
          lambda_arn = each.value.lambda_arn
        }
      }

      # MCP Server target
      dynamic "mcp_server" {
        for_each = each.value.target_type == "mcp_server" ? [1] : []
        content {
          endpoint = each.value.mcp_server_url
        }
      }
    }
  }

  # Credential provider (optional)
  dynamic "credential_provider_configuration" {
    for_each = each.value.credential_provider != null ? [each.value.credential_provider] : []
    content {
      dynamic "oauth" {
        for_each = credential_provider_configuration.value.type == "oauth2" ? [1] : []
        content {
          provider_arn = credential_provider_configuration.value.credential_provider_arn
          scopes       = credential_provider_configuration.value.scopes
        }
      }

      dynamic "api_key" {
        for_each = credential_provider_configuration.value.type == "api_key" ? [1] : []
        content {
          provider_arn              = credential_provider_configuration.value.credential_provider_arn
          credential_parameter_name = credential_provider_configuration.value.api_key_header_name
        }
      }
    }
  }
}
