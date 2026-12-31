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
  name           = "app"
  environment    = "dev"
  collection_arn = "arn:aws:aoss:us-east-1:123456789012:collection/abc"
  s3_bucket_arn  = "arn:aws:s3:::docs"
}

run "enterprise_uses_semantic_chunking" {
  command = plan

  variables {
    tier = "enterprise"
  }

  assert {
    condition     = aws_bedrockagent_data_source.this.vector_ingestion_configuration[0].chunking_configuration[0].semantic_chunking_configuration[0].max_token == 500
    error_message = "The semantic strategy needs its own settings."
  }
}

run "hierarchical_has_two_levels" {
  command = plan

  variables {
    chunking_strategy = "HIERARCHICAL"
  }

  assert {
    condition     = aws_bedrockagent_data_source.this.vector_ingestion_configuration[0].chunking_configuration[0].hierarchical_chunking_configuration[0].level_configuration[*].max_tokens == tolist([1500, 300])
    error_message = "The hierarchical strategy needs a parent and a child level."
  }
}
