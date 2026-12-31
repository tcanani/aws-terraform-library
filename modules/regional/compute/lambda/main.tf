# =============================================================================
# Lambda Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Execution Role (conditional)
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-lambda-role"
  })
}

# Basic execution policy (CloudWatch Logs)
resource "aws_iam_role_policy_attachment" "basic_execution" {
  count = local.create_role ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# VPC access policy (when VPC is configured)
resource "aws_iam_role_policy" "this" {
  count = local.create_role && length(var.policy_statements) > 0 ? 1 : 0

  name = "${local.name_prefix}-lambda-policy"
  role = aws_iam_role.this[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      for statement in var.policy_statements : {
        Effect   = "Allow"
        Action   = statement.actions
        Resource = statement.resources
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "vpc_access" {
  count = local.create_role && local.vpc_enabled ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# X-Ray tracing policy (when tracing is active)
resource "aws_iam_role_policy_attachment" "xray" {
  count = local.create_role && local.tracing_mode == "Active" ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = var.log_retention_days

  tags = merge(local.tags, {
    Name = "/aws/lambda/${local.function_name}"
  })
}

# -----------------------------------------------------------------------------
# Lambda Function
# -----------------------------------------------------------------------------

resource "aws_lambda_function" "this" {
  function_name = local.function_name
  description   = local.description
  role          = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn

  # Deployment package
  package_type = var.package_type
  filename     = var.filename
  image_uri    = var.image_uri

  # Without the hash, a new package under the same file name is never deployed
  source_code_hash = var.source_code_hash != null ? var.source_code_hash : try(filebase64sha256(var.filename), null)

  s3_bucket         = var.s3_bucket
  s3_key            = var.s3_key
  s3_object_version = var.s3_object_version

  # Runtime configuration (only for Zip packages)
  runtime = var.package_type == "Zip" ? var.runtime : null
  handler = var.package_type == "Zip" ? var.handler : null

  # Performance
  memory_size                    = local.memory_size
  timeout                        = local.timeout
  reserved_concurrent_executions = var.reserved_concurrent_executions
  architectures                  = var.architectures
  layers                         = var.layers

  # Ephemeral storage
  ephemeral_storage {
    size = var.ephemeral_storage_size
  }

  # Environment variables
  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []
    content {
      variables = var.environment_variables
    }
  }

  # VPC configuration
  dynamic "vpc_config" {
    for_each = local.vpc_enabled ? [1] : []
    content {
      subnet_ids         = var.vpc_subnet_ids
      security_group_ids = var.vpc_security_group_ids
    }
  }

  # Tracing
  tracing_config {
    mode = local.tracing_mode
  }

  # Encryption
  kms_key_arn = var.kms_key_arn

  tags = merge(local.tags, {
    Name = local.function_name
  })

  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy_attachment.basic_execution,
    aws_iam_role_policy_attachment.vpc_access,
    aws_iam_role_policy_attachment.xray,
  ]
}

# -----------------------------------------------------------------------------
# Lambda Permissions (Resource-Based Policy)
# -----------------------------------------------------------------------------

resource "aws_lambda_permission" "this" {
  for_each = { for perm in var.permissions : perm.statement_id => perm }

  statement_id   = each.value.statement_id
  action         = each.value.action
  function_name  = aws_lambda_function.this.function_name
  principal      = each.value.principal
  source_arn     = each.value.source_arn
  source_account = each.value.source_account
}
