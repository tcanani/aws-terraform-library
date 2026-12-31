mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      region = "us-east-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
  tier        = "standard"
}

run "server" {
  command = plan

  assert {
    condition     = aws_iam_role_policy_attachment.codedeploy[0].policy_arn == "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
    error_message = "The EC2 policy lives under service-role/."
  }
}

run "ecs" {
  command = plan

  variables {
    compute_platform = "ECS"
    ecs_service = {
      cluster_name = "app"
      service_name = "app"
    }
    target_group_pair = {
      prod_target_group = "blue"
      test_target_group = "green"
      prod_listener_arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/app/1/2"
    }
  }

  assert {
    condition     = aws_codedeploy_deployment_group.this[0].deployment_config_name == "CodeDeployDefault.ECSAllAtOnce"
    error_message = "Each compute platform has its own deployment configurations."
  }

  assert {
    condition     = aws_codedeploy_deployment_group.this[0].deployment_style[0].deployment_type == "BLUE_GREEN" && aws_codedeploy_deployment_group.this[0].deployment_style[0].deployment_option == "WITH_TRAFFIC_CONTROL"
    error_message = "ECS only supports blue/green with traffic control."
  }
}

run "lambda" {
  command = plan

  variables {
    compute_platform = "Lambda"
  }

  assert {
    condition     = aws_codedeploy_deployment_group.this[0].deployment_config_name == "CodeDeployDefault.LambdaAllAtOnce" && length(aws_codedeploy_deployment_group.this[0].blue_green_deployment_config) == 0
    error_message = "Lambda deployments have no blue/green instance configuration."
  }
}
