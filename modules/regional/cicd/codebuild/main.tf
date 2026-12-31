# =============================================================================
# CodeBuild Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

resource "aws_iam_role" "codebuild" {
  name = "${local.name_prefix}-codebuild-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-codebuild-role"
  })
}

resource "aws_iam_role_policy" "codebuild" {
  name = "${local.name_prefix}-codebuild-policy"
  role = aws_iam_role.codebuild.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Effect = "Allow"
          Action = [
            "logs:CreateLogGroup",
            "logs:CreateLogStream",
            "logs:PutLogEvents"
          ]
          Resource = [
            "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:log-group:${local.log_group_name}",
            "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:log-group:${local.log_group_name}:*"
          ]
        }
      ],
      length(local.bucket_arns) > 0 ? [
        {
          Effect = "Allow"
          Action = [
            "s3:GetObject",
            "s3:GetObjectVersion",
            "s3:GetBucketVersioning",
            "s3:PutObject"
          ]
          Resource = concat(local.bucket_arns, [for arn in local.bucket_arns : "${arn}/*"])
        }
      ] : [],
      local.privileged_mode ? [
        {
          Effect = "Allow"
          Action = [
            "ecr:BatchCheckLayerAvailability",
            "ecr:CompleteLayerUpload",
            "ecr:GetAuthorizationToken",
            "ecr:InitiateLayerUpload",
            "ecr:PutImage",
            "ecr:UploadLayerPart",
            "ecr:BatchGetImage",
            "ecr:GetDownloadUrlForLayer"
          ]
          Resource = ["*"]
        }
      ] : [],
      var.vpc_config != null ? [
        {
          Effect = "Allow"
          Action = [
            "ec2:CreateNetworkInterface",
            "ec2:DescribeDhcpOptions",
            "ec2:DescribeNetworkInterfaces",
            "ec2:DeleteNetworkInterface",
            "ec2:DescribeSubnets",
            "ec2:DescribeSecurityGroups",
            "ec2:DescribeVpcs",
            "ec2:CreateNetworkInterfacePermission"
          ]
          Resource = ["*"]
        }
      ] : [],
      var.kms_key_arn != null ? [
        {
          Effect = "Allow"
          Action = [
            "kms:Decrypt",
            "kms:Encrypt",
            "kms:GenerateDataKey"
          ]
          Resource = [var.kms_key_arn]
        }
      ] : []
    )
  })
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  name              = local.log_group_name
  retention_in_days = local.log_retention_days

  tags = merge(local.tags, {
    Name = local.log_group_name
  })
}

# -----------------------------------------------------------------------------
# CodeBuild Project
# -----------------------------------------------------------------------------

resource "aws_codebuild_project" "this" {
  name                   = local.project_name
  description            = "CodeBuild project for ${local.name_prefix}"
  build_timeout          = local.build_timeout
  queued_timeout         = local.queued_timeout
  service_role           = aws_iam_role.codebuild.arn
  concurrent_build_limit = local.concurrent_build_limit

  encryption_key = var.kms_key_arn

  artifacts {
    type     = var.artifact_type
    location = var.artifact_location
  }

  environment {
    compute_type    = local.build_compute_type
    image           = var.build_image
    type            = "LINUX_CONTAINER"
    privileged_mode = local.privileged_mode

    dynamic "environment_variable" {
      for_each = var.environment_variables
      content {
        name  = environment_variable.value.name
        value = environment_variable.value.value
        type  = environment_variable.value.type
      }
    }
  }

  source {
    type      = var.source_type
    location  = var.source_location
    buildspec = var.buildspec
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.this.name
      status     = "ENABLED"
    }

    dynamic "s3_logs" {
      for_each = var.s3_logs_bucket != null ? [1] : []
      content {
        status   = "ENABLED"
        location = "${var.s3_logs_bucket}/${local.name_prefix}/build-logs"
      }
    }
  }

  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [var.vpc_config] : []
    content {
      vpc_id             = vpc_config.value.vpc_id
      subnets            = vpc_config.value.subnets
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  dynamic "cache" {
    for_each = var.cache_type != "NO_CACHE" ? [1] : []
    content {
      type     = var.cache_type
      location = var.cache_type == "S3" ? var.cache_location : null
      modes    = var.cache_type == "LOCAL" ? ["LOCAL_DOCKER_LAYER_CACHE", "LOCAL_SOURCE_CACHE"] : null
    }
  }

  tags = merge(local.tags, {
    Name = local.project_name
  })
}

check "pipeline_bucket_is_known" {
  assert {
    condition     = (var.source_type != "CODEPIPELINE" && var.artifact_type != "CODEPIPELINE") || length(var.bucket_arns) > 0
    error_message = "Builds started by CodePipeline need its artifact bucket in bucket_arns, or they cannot read the source."
  }
}
