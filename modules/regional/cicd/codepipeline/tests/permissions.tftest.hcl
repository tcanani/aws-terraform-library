mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  stages = [
    { name = "Source", actions = [{ name = "s", category = "Source", owner = "AWS", provider = "S3", version = "1", configuration = { S3Bucket = "b", S3ObjectKey = "k" }, output_artifacts = ["o"] }] },
    { name = "Build", actions = [{ name = "b", category = "Build", owner = "AWS", provider = "CodeBuild", version = "1", configuration = { ProjectName = "p" }, input_artifacts = ["o"] }] }
  ]
  name        = "app"
  environment = "dev"
  tier        = "starter"
}

run "role_reaches_only_its_buckets" {
  command = plan

  variables {
    source_bucket_arns = ["arn:aws:s3:::source"]
  }

  assert {
    condition = alltrue([
      for s in jsondecode(aws_iam_role_policy.codepipeline[0].policy).Statement : !contains(s.Resource, "*") if anytrue([for a in s.Action : startswith(a, "s3:") || a == "iam:PassRole"])
    ])
    error_message = "S3 and PassRole must not cover the whole account."
  }

  assert {
    condition     = strcontains(aws_iam_role_policy.codepipeline[0].policy, "arn:aws:s3:::source/*") && strcontains(aws_iam_role_policy.codepipeline[0].policy, "arn:aws:s3:::app-dev-pipeline-artifacts-123456789012/*")
    error_message = "The pipeline needs its artifact bucket and the source buckets."
  }
}

run "role_reaches_only_the_targets_of_the_stages" {
  command = plan

  variables {
    stages = [
      { name = "Source", actions = [{ name = "s", category = "Source", owner = "AWS", provider = "S3", version = "1", configuration = { S3Bucket = "b", S3ObjectKey = "k" }, output_artifacts = ["o"] }] },
      { name = "Build", actions = [{ name = "b", category = "Build", owner = "AWS", provider = "CodeBuild", version = "1", configuration = { ProjectName = "p" }, input_artifacts = ["o"], output_artifacts = ["i"] }] },
      { name = "Approve", actions = [{ name = "a", category = "Approval", owner = "AWS", provider = "Manual", version = "1", configuration = { NotificationArn = "arn:aws:sns:us-east-1:123456789012:approvals" } }] },
      { name = "Deploy", actions = [{ name = "d", category = "Deploy", owner = "AWS", provider = "ECS", version = "1", configuration = { ClusterName = "c", ServiceName = "web" }, input_artifacts = ["i"] }] }
    ]
  }

  assert {
    condition = toset(flatten([
      for s in jsondecode(aws_iam_role_policy.codepipeline[0].policy).Statement : s.Resource if !startswith(s.Action[0], "s3:") && s.Action[0] != "iam:PassRole"
      ])) == toset([
      "arn:aws:codebuild:us-east-1:123456789012:project/p",
      "arn:aws:sns:us-east-1:123456789012:approvals",
      "arn:aws:ecs:us-east-1:123456789012:service/c/web",
      "*"
    ])
    error_message = "Each action must reach only the target named in its configuration."
  }

  assert {
    condition = [
      for s in jsondecode(aws_iam_role_policy.codepipeline[0].policy).Statement : s.Action if contains(s.Resource, "*")
    ] == [["ecs:DescribeTaskDefinition", "ecs:RegisterTaskDefinition"]]
    error_message = "Only the task definitions may be open to the whole account."
  }

  assert {
    condition     = !strcontains(aws_iam_role_policy.codepipeline[0].policy, "lambda:") && !strcontains(aws_iam_role_policy.codepipeline[0].policy, "codedeploy:")
    error_message = "Services the pipeline does not use must not be in the policy."
  }
}
