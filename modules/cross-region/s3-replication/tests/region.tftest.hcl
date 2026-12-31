mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      name   = "us-east-1"
      region = "us-east-1"
    }
  }
}

variables {
  name              = "app"
  environment       = "dev"
  source_bucket_arn = "arn:aws:s3:::app"
  source_bucket_id  = "app"
}

run "destination_goes_to_its_region" {
  command = plan

  variables {
    destination_region = "us-west-2"
  }

  assert {
    condition     = aws_s3_bucket.destination[0].region == "us-west-2"
    error_message = "The destination must be in the region that was asked for."
  }
}

run "same_region_raises_a_warning" {
  command = plan

  expect_failures = [check.destination_is_another_region]
}
