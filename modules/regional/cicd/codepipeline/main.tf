# =============================================================================
# CodePipeline Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# IAM Role
# -----------------------------------------------------------------------------

resource "aws_iam_role" "codepipeline" {
  count = local.enabled ? 1 : 0

  name = "${local.name_prefix}-codepipeline-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codepipeline.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-codepipeline-role"
  })
}

resource "aws_iam_role_policy" "codepipeline" {
  count = local.enabled ? 1 : 0

  name = "${local.name_prefix}-codepipeline-policy"
  role = aws_iam_role.codepipeline[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Effect = "Allow"
          Action = [
            "s3:GetBucketAcl",
            "s3:GetBucketLocation",
            "s3:GetBucketVersioning"
          ]
          Resource = concat([local.artifact_bucket_arn], var.source_bucket_arns)
        },
        {
          Effect = "Allow"
          Action = [
            "s3:GetObject",
            "s3:GetObjectVersion"
          ]
          Resource = [for arn in concat([local.artifact_bucket_arn], var.source_bucket_arns) : "${arn}/*"]
        },
        {
          Effect = "Allow"
          Action = [
            "s3:PutObject",
            "s3:PutObjectAcl"
          ]
          Resource = ["${local.artifact_bucket_arn}/*"]
        },
      ],
      # Each action provider in use gets access to the targets named in the stages
      length(local.codebuild_projects) > 0 ? [
        {
          Effect = "Allow"
          Action = [
            "codebuild:BatchGetBuildBatches",
            "codebuild:BatchGetBuilds",
            "codebuild:StartBuild",
            "codebuild:StartBuildBatch",
            "codebuild:StopBuild"
          ]
          Resource = [for name in local.codebuild_projects : "arn:aws:codebuild:${local.region_account}:project/${name}"]
        }
      ] : [],
      length(local.codedeploy_applications) > 0 ? [
        {
          Effect = "Allow"
          Action = [
            "codedeploy:CreateDeployment",
            "codedeploy:GetApplication",
            "codedeploy:GetApplicationRevision",
            "codedeploy:GetDeployment",
            "codedeploy:GetDeploymentGroup",
            "codedeploy:RegisterApplicationRevision"
          ]
          Resource = flatten([for name in local.codedeploy_applications : [
            "arn:aws:codedeploy:${local.region_account}:application:${name}",
            "arn:aws:codedeploy:${local.region_account}:deploymentgroup:${name}/*"
          ]])
        }
      ] : [],
      length(local.codedeploy_applications) > 0 ? [
        {
          Effect   = "Allow"
          Action   = ["codedeploy:GetDeploymentConfig"]
          Resource = ["arn:aws:codedeploy:${local.region_account}:deploymentconfig:*"]
        }
      ] : [],
      length(local.ecs_services) > 0 ? [
        {
          Effect = "Allow"
          Action = [
            "ecs:DescribeServices",
            "ecs:UpdateService"
          ]
          Resource = [for service in local.ecs_services : "arn:aws:ecs:${local.region_account}:service/${service}"]
        }
      ] : [],
      local.deploys_to_ecs ? [
        {
          Effect = "Allow"
          Action = [
            "ecs:DescribeTaskDefinition",
            "ecs:RegisterTaskDefinition"
          ]
          Resource = ["*"] # AWS asks for every task definition here
        }
      ] : [],
      local.deploys_to_ecs ? [
        {
          Effect = "Allow"
          Action = [
            "iam:PassRole"
          ]
          Resource = var.passable_role_arns != null ? var.passable_role_arns : ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/*"]
          Condition = {
            StringEquals = {
              "iam:PassedToService" = [
                "ecs.amazonaws.com",
                "ecs-tasks.amazonaws.com"
              ]
            }
          }
        }
      ] : [],
      length(local.lambda_functions) > 0 ? [
        {
          Effect   = "Allow"
          Action   = ["lambda:InvokeFunction"]
          Resource = [for name in local.lambda_functions : "arn:aws:lambda:${local.region_account}:function:${name}"]
        }
      ] : [],
      length(local.lambda_functions) > 0 ? [
        {
          Effect   = "Allow"
          Action   = ["lambda:ListFunctions"]
          Resource = ["*"] # this action has no narrower scope
        }
      ] : [],
      length(local.approval_topics) > 0 ? [
        {
          Effect   = "Allow"
          Action   = ["sns:Publish"]
          Resource = local.approval_topics
        }
      ] : [],
      var.connection_arn != null ? [
        {
          Effect = "Allow"
          Action = [
            "codestar-connections:UseConnection"
          ]
          Resource = [var.connection_arn]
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
# S3 Artifact Bucket (conditional)
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "artifacts" {
  count = local.enabled && local.create_artifact_bucket ? 1 : 0

  bucket = local.artifact_bucket_name

  tags = merge(local.tags, {
    Name = local.artifact_bucket_name
  })
}

resource "aws_s3_bucket_versioning" "artifacts" {
  count = local.enabled && local.create_artifact_bucket ? 1 : 0

  bucket = aws_s3_bucket.artifacts[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  count = local.enabled && local.create_artifact_bucket ? 1 : 0

  bucket = aws_s3_bucket.artifacts[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.kms_key_arn != null ? "aws:kms" : "AES256"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  count = local.enabled && local.create_artifact_bucket ? 1 : 0

  bucket = aws_s3_bucket.artifacts[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------------
# CodePipeline
# -----------------------------------------------------------------------------

resource "aws_codepipeline" "this" {
  count = local.enabled ? 1 : 0

  name           = local.pipeline_name
  role_arn       = aws_iam_role.codepipeline[0].arn
  pipeline_type  = local.pipeline_type
  execution_mode = local.execution_mode

  artifact_store {
    location = local.create_artifact_bucket ? aws_s3_bucket.artifacts[0].id : var.artifact_bucket_name
    type     = "S3"

    dynamic "encryption_key" {
      for_each = var.kms_key_arn != null ? [1] : []
      content {
        id   = var.kms_key_arn
        type = "KMS"
      }
    }
  }

  dynamic "stage" {
    for_each = var.stages
    content {
      name = stage.value.name

      dynamic "action" {
        for_each = stage.value.actions
        content {
          name             = action.value.name
          category         = action.value.category
          owner            = action.value.owner
          provider         = action.value.provider
          version          = action.value.version
          configuration    = action.value.configuration
          input_artifacts  = action.value.input_artifacts
          output_artifacts = action.value.output_artifacts
          run_order        = action.value.run_order
        }
      }
    }
  }

  tags = merge(local.tags, {
    Name = local.pipeline_name
  })
}
