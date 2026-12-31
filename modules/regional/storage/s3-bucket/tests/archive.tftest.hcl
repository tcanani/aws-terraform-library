mock_provider "aws" {}

variables {
  name        = "app"
  environment = "dev"
  tier        = "enterprise"
}

run "objects_stay_readable" {
  command = plan
  assert {
    condition     = length(aws_s3_bucket_intelligent_tiering_configuration.this) == 0
    error_message = "Archived objects need a restore before they can be read, so archiving must be asked for."
  }
}

run "archive_is_opt_in" {
  command = plan
  variables {
    intelligent_tiering_archive_enabled = true
  }
  assert {
    condition     = length(aws_s3_bucket_intelligent_tiering_configuration.this) == 1
    error_message = "The caller must be able to turn the archive tiers on."
  }
}
