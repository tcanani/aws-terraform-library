# OpenSearch Serverless

Creates an Amazon OpenSearch Serverless collection with its encryption, network and data access policies.

## Features

- Collections for vector search, full-text search or time series
- Encryption with an AWS owned key or your own KMS key
- Public endpoint, or private access through a VPC endpoint
- Data access limited to the IAM principals you list

## Usage

### Vector search, public endpoint

The endpoint is reachable from the internet, and every request still needs IAM permission.

```hcl
module "search" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/opensearch-serverless?ref=main"

  name        = "myapp"
  environment = "dev"
  tier        = "starter"

  access_policy_principals = [aws_iam_role.app.arn]
}
```

### Private, with your own key

```hcl
resource "aws_opensearchserverless_vpc_endpoint" "this" {
  name               = "myapp-production"
  vpc_id             = module.vpc.id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.search_sg.id]
}

module "search" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/data/opensearch-serverless?ref=main"

  name        = "myapp"
  environment = "production"
  tier        = "standard"

  vpc_endpoint_id          = aws_opensearchserverless_vpc_endpoint.this.id
  kms_key_arn              = module.kms.arn
  access_policy_principals = [aws_iam_role.app.arn]
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Standby replicas | Disabled | Enabled | Enabled | Enabled |
| Network | Public | Public | VPC | VPC |
| Encryption | AWS owned key | AWS owned key | Your KMS key, when `kms_key_arn` is set | Your KMS key, when `kms_key_arn` is set |

## Notes

- Access needs both: a principal in `access_policy_principals`, and `aoss:APIAccessAll` in its IAM policy.
- The module does not create indexes. They are created through the OpenSearch API.
- For a Bedrock knowledge base, [bedrock-knowledge-base](../bedrock-knowledge-base/) creates its own vector store and does not need a collection.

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
| access_policy_principals | List of IAM principal ARNs for data access to the collection | `list(string)` | `[]` | no |
| collection_type | Type of OpenSearch Serverless collection (VECTORSEARCH, SEARCH, TIMESERIES) | `string` | `"VECTORSEARCH"` | no |
| description | Description of the OpenSearch Serverless collection | `string` | `null` | no |
| kms_key_arn | KMS key ARN for customer-managed encryption (overrides tier default) | `string` | `null` | no |
| network_policy_type | Network policy type: public or vpc (overrides tier default) | `string` | `null` | no |
| standby_replicas | Standby replicas configuration: ENABLED or DISABLED (overrides tier default) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| vpc_endpoint_id | VPC endpoint ID for OpenSearch Serverless (required when network_policy_type = vpc) | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | OpenSearch Serverless collection ARN |
| config | Resolved configuration for this OpenSearch Serverless collection |
| id | OpenSearch Serverless collection ID |
| name | OpenSearch Serverless collection name |
<!-- END_TF_DOCS -->
