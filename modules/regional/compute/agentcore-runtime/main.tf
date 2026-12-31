# =============================================================================
# AgentCore Runtime Module - Main Resources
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

  name = "${local.name_prefix}-agentcore-runtime-role"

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
    Name = "${local.name_prefix}-agentcore-runtime-role"
  })
}

resource "aws_iam_role_policy" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-agentcore-runtime-policy"
  role = aws_iam_role.this[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      # ECR access for container artifacts
      var.artifact_type == "container" ? [
        {
          Sid    = "ECRAccess"
          Effect = "Allow"
          Action = [
            "ecr:GetAuthorizationToken",
            "ecr:BatchGetImage",
            "ecr:GetDownloadUrlForLayer",
            "ecr:BatchCheckLayerAvailability"
          ]
          Resource = "*"
        }
      ] : [],
      # S3 access for code artifacts
      var.artifact_type == "code" && var.code_s3_bucket != null ? [
        {
          Sid    = "S3CodeAccess"
          Effect = "Allow"
          Action = [
            "s3:GetObject",
            "s3:GetObjectVersion"
          ]
          Resource = "arn:aws:s3:::${var.code_s3_bucket}/*"
        }
      ] : [],
      # Bedrock model invocation
      [
        {
          Sid    = "BedrockInvokeModel"
          Effect = "Allow"
          Action = [
            "bedrock:InvokeModel",
            "bedrock:InvokeModelWithResponseStream"
          ]
          Resource = "arn:aws:bedrock:${data.aws_region.current.region}::foundation-model/*"
        }
      ],
      # CloudWatch Logs
      [
        {
          Sid    = "CloudWatchLogs"
          Effect = "Allow"
          Action = [
            "logs:CreateLogGroup",
            "logs:CreateLogStream",
            "logs:PutLogEvents"
          ]
          Resource = "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:*"
        }
      ]
    )
  })
}

# -----------------------------------------------------------------------------
# AgentCore Runtime
# -----------------------------------------------------------------------------

resource "aws_bedrockagentcore_agent_runtime" "this" {
  agent_runtime_name = local.runtime_name
  description        = local.description
  role_arn           = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn

  # Artifact configuration (container or code)
  agent_runtime_artifact {
    dynamic "container_configuration" {
      for_each = var.artifact_type == "container" ? [1] : []
      content {
        container_uri = var.container_uri
      }
    }

    dynamic "code_configuration" {
      for_each = var.artifact_type == "code" ? [1] : []
      content {
        code {
          s3 {
            bucket     = var.code_s3_bucket
            prefix     = var.code_s3_prefix
            version_id = var.code_s3_version_id
          }
        }
        runtime     = var.code_runtime
        entry_point = var.code_entry_point
      }
    }
  }

  # Network configuration
  network_configuration {
    network_mode = local.network_mode

    dynamic "network_mode_config" {
      for_each = local.vpc_enabled ? [1] : []
      content {
        security_groups = var.vpc_security_group_ids
        subnets         = var.vpc_subnet_ids
      }
    }
  }

  # Protocol configuration
  protocol_configuration {
    server_protocol = local.server_protocol
  }

  # JWT auth (conditional)
  dynamic "authorizer_configuration" {
    for_each = local.enable_jwt_auth ? [1] : []
    content {
      custom_jwt_authorizer {
        discovery_url    = var.jwt_discovery_url
        allowed_audience = length(var.jwt_allowed_audience) > 0 ? var.jwt_allowed_audience : null
        allowed_clients  = length(var.jwt_allowed_clients) > 0 ? var.jwt_allowed_clients : null
        allowed_scopes   = length(var.jwt_allowed_scopes) > 0 ? var.jwt_allowed_scopes : null
      }
    }
  }

  # Lifecycle configuration
  lifecycle_configuration {
    idle_runtime_session_timeout = local.idle_session_timeout
    max_lifetime                 = local.max_lifetime
  }

  # Environment variables
  environment_variables = length(var.environment_variables) > 0 ? var.environment_variables : null

  tags = merge(local.tags, {
    Name = local.name_prefix
  })

  depends_on = [
    aws_iam_role_policy.this,
  ]
}

# -----------------------------------------------------------------------------
# AgentCore Runtime Endpoint (optional)
# -----------------------------------------------------------------------------

resource "aws_bedrockagentcore_agent_runtime_endpoint" "this" {
  count = var.create_endpoint ? 1 : 0

  name             = coalesce(var.endpoint_name, "${local.name_prefix}-endpoint")
  agent_runtime_id = aws_bedrockagentcore_agent_runtime.this.agent_runtime_id
  description      = "Endpoint for ${local.name_prefix}"

  tags = merge(local.tags, {
    Name = coalesce(var.endpoint_name, "${local.name_prefix}-endpoint")
  })
}
