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

  mock_resource "aws_s3vectors_index" {
    defaults = {
      index_arn = "arn:aws:s3vectors:us-east-1:123456789012:bucket/app-dev-vectors/index/bedrock-knowledge-base-index"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }
}

variables {
  name          = "app"
  environment   = "dev"
  tier          = "standard"
  s3_bucket_arn = "arn:aws:s3:::docs"
}

run "creates_its_own_vector_store" {
  command = apply

  assert {
    condition     = aws_s3vectors_index.this[0].dimension == 512 && aws_bedrockagent_knowledge_base.this.storage_configuration[0].s3_vectors_configuration[0].index_arn == aws_s3vectors_index.this[0].index_arn
    error_message = "The index must match the embeddings and be the one the knowledge base uses."
  }

  assert {
    condition     = strcontains(aws_iam_role_policy.this[0].policy, "s3vectors:QueryVectors") && !strcontains(aws_iam_role_policy.this[0].policy, "aoss:")
    error_message = "The role needs access to the vector store in use, and only to that one."
  }
}

run "opensearch_is_still_available" {
  command = apply

  variables {
    vector_store   = "OPENSEARCH_SERVERLESS"
    collection_arn = "arn:aws:aoss:us-east-1:123456789012:collection/abc"
  }

  assert {
    condition     = length(aws_s3vectors_index.this) == 0 && aws_bedrockagent_knowledge_base.this.storage_configuration[0].opensearch_serverless_configuration[0].collection_arn == "arn:aws:aoss:us-east-1:123456789012:collection/abc"
    error_message = "An existing collection must remain an option."
  }
}

run "opensearch_needs_a_collection" {
  command = plan

  variables {
    vector_store = "OPENSEARCH_SERVERLESS"
  }

  expect_failures = [var.collection_arn]
}
