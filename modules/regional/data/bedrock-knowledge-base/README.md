# Bedrock Knowledge Base

Terraform module for Amazon Bedrock Knowledge Base with an S3 data source. The vectors go to S3 Vectors by default, or to an OpenSearch Serverless collection.

## Features

- Amazon Bedrock Knowledge Base with vector search
- S3 data source with configurable inclusion prefixes
- S3 Vectors bucket and index created by the module, with no cost while idle besides storage
- Or an existing OpenSearch Serverless collection and index
- Configurable embedding model and dimensions
- Chunking strategies: FIXED_SIZE, HIERARCHICAL, SEMANTIC, NONE
- Automatic IAM role creation (or bring your own)
- Tier-based defaults for embedding dimensions and chunking

## Usage

### Basic (with tier)

```hcl
module "bedrock_kb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/bedrock-knowledge-base?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  s3_bucket_arn  = module.s3.arn
}
```

### Enterprise with semantic chunking

```hcl
module "bedrock_kb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/bedrock-knowledge-base?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "enterprise"

  s3_bucket_arn         = module.s3.arn
  s3_inclusion_prefixes = ["documents/", "knowledge/"]
}
```

### Custom configuration

```hcl
module "bedrock_kb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/bedrock-knowledge-base?ref=main"

  name        = "myapp"
  environment = "production"

  s3_bucket_arn        = module.s3.arn
  embedding_model_id   = "amazon.titan-embed-text-v2:0"
  embedding_dimensions = 512
  chunking_strategy    = "FIXED_SIZE"
  max_tokens           = 500
  overlap_percentage   = 15
}
```

### With existing IAM role

```hcl
module "bedrock_kb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/bedrock-knowledge-base?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  s3_bucket_arn  = module.s3.arn
  create_role    = false
  role_arn       = aws_iam_role.bedrock.arn
}
```

### With OpenSearch Serverless

Choose it for hybrid search (text and vectors), which S3 Vectors does not support.

```hcl
module "bedrock_kb" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/bedrock-knowledge-base?ref=main"

  name        = "myapp"
  environment = "production"

  vector_store      = "OPENSEARCH_SERVERLESS"
  collection_arn    = module.opensearch.arn
  vector_index_name = "documents"
  s3_bucket_arn     = module.s3.arn
}
```

Before the apply:

- Create the vector index in the collection. The AWS provider has no resource for it. Its engine must be `faiss`, with the dimensions of the embedding model.
- Add the role of the knowledge base (output `role_arn`) to the data access policy of the collection.

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Embedding Dimensions | 256 | 256 | 512 | 1024 |
| Chunking Strategy | FIXED_SIZE | FIXED_SIZE | FIXED_SIZE | SEMANTIC |
| Max Tokens | 300 | 300 | 500 | 500 |
| Overlap Percentage | 20 | 20 | 20 | 20 |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix | `string` | n/a | yes |
| environment | Environment | `string` | n/a | yes |
| tier | Preset tier | `string` | `null` | no |
| vector_store | `S3_VECTORS` or `OPENSEARCH_SERVERLESS` | `string` | `"S3_VECTORS"` | no |
| collection_arn | OpenSearch Serverless collection ARN | `string` | `null` | with OpenSearch Serverless |
| s3_bucket_arn | S3 bucket ARN for data source | `string` | n/a | yes |
| s3_inclusion_prefixes | S3 key prefixes to include | `list(string)` | `[]` | no |
| embedding_model_id | Foundation model for embeddings | `string` | `"amazon.titan-embed-text-v2:0"` | no |
| embedding_dimensions | Vector dimensions | `number` | tier default | no |
| chunking_strategy | Chunking strategy | `string` | tier default | no |
| max_tokens | Max tokens per chunk | `number` | tier default | no |
| overlap_percentage | Token overlap percentage | `number` | tier default | no |
| semantic_chunking | Settings of the SEMANTIC strategy (`buffer_size`, `breakpoint_percentile_threshold`) | `object` | `{}` | no |
| hierarchical_chunking | Settings of the HIERARCHICAL strategy (`parent_max_tokens`, `child_max_tokens`, `overlap_tokens`) | `object` | `{}` | no |
| vector_index_name | Vector index name | `string` | `"bedrock-knowledge-base-index"` | no |
| vector_field | Embedding field name | `string` | `"bedrock-vector"` | no |
| text_field | Text chunk field name | `string` | `"AMAZON_BEDROCK_TEXT_CHUNK"` | no |
| metadata_field | Metadata field name | `string` | `"AMAZON_BEDROCK_METADATA"` | no |
| create_role | Create IAM role | `bool` | `true` | no |
| role_arn | Existing IAM role ARN | `string` | `null` | no |
| data_source_name | Data source name | `string` | auto | no |
| tags | Additional tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Bedrock Knowledge Base ID |
| arn | Bedrock Knowledge Base ARN |
| name | Bedrock Knowledge Base name |
| role_arn | Role used by the knowledge base |
| config | Resolved configuration (knowledge_base_id, vector_store, vector_index_arn, data_source_id, role_arn, embedding_model_id, collection_arn) |

Generated by terraform-docs.
