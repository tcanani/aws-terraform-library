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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.0, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| s3_bucket_arn | S3 bucket ARN for data source | `string` | n/a | yes |
| chunking_strategy | Chunking strategy: FIXED_SIZE, HIERARCHICAL, SEMANTIC, NONE (overrides tier default) | `string` | `null` | no |
| collection_arn | OpenSearch Serverless collection ARN. Required with vector_store = OPENSEARCH_SERVERLESS, and only used by it | `string` | `null` | no |
| create_role | Whether to create an IAM role for the knowledge base (set false to use existing) | `bool` | `true` | no |
| data_source_name | Name for the S3 data source (defaults to name_prefix-s3) | `string` | `null` | no |
| embedding_dimensions | Vector embedding dimensions (overrides tier default) | `number` | `null` | no |
| embedding_model_id | Foundation model ID for embeddings (e.g., amazon.titan-embed-text-v2:0) | `string` | `"amazon.titan-embed-text-v2:0"` | no |
| hierarchical_chunking | Settings of the HIERARCHICAL strategy | <pre>object({<br/>    parent_max_tokens = optional(number, 1500)<br/>    child_max_tokens  = optional(number, 300)<br/>    overlap_tokens    = optional(number, 60)<br/>  })</pre> | `{}` | no |
| max_tokens | Maximum tokens per chunk for the FIXED_SIZE and SEMANTIC strategies (overrides tier default) | `number` | `null` | no |
| metadata_field | Field name for metadata in OpenSearch index | `string` | `"AMAZON_BEDROCK_METADATA"` | no |
| overlap_percentage | Token overlap percentage between chunks (overrides tier default) | `number` | `null` | no |
| role_arn | Existing IAM role ARN for the knowledge base (when create_role = false) | `string` | `null` | no |
| s3_inclusion_prefixes | S3 key prefixes to include in the data source | `list(string)` | `[]` | no |
| semantic_chunking | Settings of the SEMANTIC strategy. The size of the chunks comes from max_tokens | <pre>object({<br/>    buffer_size                     = optional(number, 1)<br/>    breakpoint_percentile_threshold = optional(number, 95)<br/>  })</pre> | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| text_field | Field name for text chunks in OpenSearch index | `string` | `"AMAZON_BEDROCK_TEXT_CHUNK"` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| vector_field | Field name for vector embeddings in OpenSearch index | `string` | `"bedrock-vector"` | no |
| vector_index_name | Vector index name. S3 Vectors: created by this module. OpenSearch Serverless: must already exist in the collection | `string` | `"bedrock-knowledge-base-index"` | no |
| vector_store | Where the vectors are kept: S3_VECTORS (created by this module) or OPENSEARCH_SERVERLESS (an existing collection and index) | `string` | `"S3_VECTORS"` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | Bedrock Knowledge Base ARN |
| config | Resolved configuration for this Bedrock Knowledge Base |
| id | Bedrock Knowledge Base ID |
| name | Bedrock Knowledge Base name |
| role_arn | Role used by the knowledge base. With OpenSearch Serverless, add it to the data access policy of the collection |
<!-- END_TF_DOCS -->
