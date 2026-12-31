# =============================================================================
# CI/CD Stack Composition - Main
# =============================================================================
# Combines: CodeBuild, CodePipeline, CodeDeploy
# =============================================================================

# -----------------------------------------------------------------------------
# CodeBuild
# -----------------------------------------------------------------------------

module "codebuild" {
  source  = "app.terraform.io/canani/module-codebuild/aws"
  version = "~> 1.0"
  count  = local.enabled ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  source_type     = var.source_type
  source_location = var.source_location
  buildspec       = var.buildspec
  build_image     = var.build_image

  environment_variables = var.environment_variables
  vpc_config            = var.vpc_config
  kms_key_arn           = var.kms_key_arn
  bucket_arns           = concat(module.codepipeline[*].artifact_bucket_arn, var.build_bucket_arns)

  tags = local.tags
}

# -----------------------------------------------------------------------------
# CodePipeline
# -----------------------------------------------------------------------------

module "codepipeline" {
  source  = "app.terraform.io/canani/module-codepipeline/aws"
  version = "~> 1.0"
  count  = local.enabled && local.create_pipeline ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  stages         = var.stages
  connection_arn = var.connection_arn
  kms_key_arn    = var.kms_key_arn

  tags = local.tags
}

# -----------------------------------------------------------------------------
# CodeDeploy
# -----------------------------------------------------------------------------

module "codedeploy" {
  source  = "app.terraform.io/canani/module-codedeploy/aws"
  version = "~> 1.0"
  count  = local.enabled && local.create_deploy ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  compute_platform      = var.compute_platform
  ec2_tag_filters       = var.ec2_tag_filters
  autoscaling_groups    = var.autoscaling_groups
  ecs_service           = var.ecs_service
  target_group_pair     = var.target_group_pair
  trigger_sns_topic_arn = var.trigger_sns_topic_arn

  tags = local.tags
}
