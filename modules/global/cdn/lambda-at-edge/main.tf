# =============================================================================
# Lambda@Edge Module - Main Resources
# =============================================================================
# Lambda@Edge functions must be deployed in us-east-1.
# They do NOT support VPC configuration or environment variables.
# Published versions are required for CloudFront association.
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Execution Role (conditional)
# -----------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  count = local.create_role ? 1 : 0

  name = "${local.name_prefix}-edge-role"

  # Lambda@Edge requires trust from BOTH lambda and edgelambda services
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = [
            "lambda.amazonaws.com",
            "edgelambda.amazonaws.com"
          ]
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-edge-role"
  })
}

# Basic execution policy (CloudWatch Logs)
resource "aws_iam_role_policy_attachment" "basic_execution" {
  count = local.create_role ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group
# -----------------------------------------------------------------------------
# Lambda@Edge logs are created in the region where the function executes.
# The primary log group is in us-east-1.

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/us-east-1.${local.function_name}"
  retention_in_days = local.log_retention_days

  tags = merge(local.tags, {
    Name = "/aws/lambda/us-east-1.${local.function_name}"
  })
}

# -----------------------------------------------------------------------------
# Lambda@Edge Function
# -----------------------------------------------------------------------------

resource "aws_lambda_function" "this" {
  function_name = local.function_name
  description   = local.description
  role          = local.create_role ? aws_iam_role.this[0].arn : var.execution_role_arn

  # Deployment package (Zip only - Lambda@Edge does not support container images)
  filename          = var.filename
  source_code_hash  = var.source_code_hash != null ? var.source_code_hash : try(filebase64sha256(var.filename), null)
  s3_bucket         = var.s3_bucket
  s3_key            = var.s3_key
  s3_object_version = var.s3_object_version

  # Runtime configuration
  runtime = var.runtime
  handler = var.handler

  # Performance (constrained by event type)
  memory_size = local.memory_size
  timeout     = local.timeout

  # Lambda@Edge requires published versions for CloudFront association
  publish = true

  # Lambda@Edge does NOT support:
  # - environment variables
  # - VPC configuration
  # - container images
  # - arm64 architecture
  # - ephemeral storage > 512 MB
  # - layers (for viewer events)

  tags = merge(local.tags, {
    Name = local.function_name
  })

  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy_attachment.basic_execution,
  ]
}
