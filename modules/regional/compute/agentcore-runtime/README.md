# AgentCore Runtime Module

Runs AI agents on Amazon Bedrock AgentCore, from a container image or from Python code.

## Resources created

- `aws_bedrockagentcore_agent_runtime` — Serverless runtime, with an isolated microVM per session
- `aws_bedrockagentcore_agent_runtime_endpoint` — Additional endpoint (optional)
- `aws_iam_role` + `aws_iam_role_policy` — Execution role (when `create_role` is true)

## Usage

```hcl
module "agentcore_runtime" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/compute/agentcore-runtime?ref=main"

  name        = "my-agent"
  environment = "production"
  tier        = "starter"

  artifact_type = "container"
  container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-agent:latest"

  environment_variables = {
    MODEL_ID = "anthropic.claude-sonnet-4-20250514"
  }
}
```

## Models

By default the agent may call every Bedrock model and inference profile of the account. Set `model_arns` to limit it. An inference profile also needs the model ARN of each region it uses.

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Network Mode | PUBLIC | PUBLIC | VPC | VPC |
| Protocol | HTTP | MCP | MCP | A2A |
| JWT Auth | No | No | Yes | Yes |
| Idle Timeout | 900s | 900s | 900s | 1800s |
| Max Lifetime | 8h | 8h | 8h | 8h |

## Artifact Types

### Container (ECR)
```hcl
artifact_type = "container"
container_uri = "123456789012.dkr.ecr.us-east-1.amazonaws.com/agent:latest"
```

### Code (S3 + Python)
```hcl
artifact_type    = "code"
code_s3_bucket   = "my-bucket"
code_s3_prefix   = "agent-code/"
code_runtime     = "PYTHON_3_12"
code_entry_point = ["main.py"]
```

## Known Limitations

- **VPC mode:** AgentCore's network interfaces can outlive the runtime and hold up `terraform destroy`, which then fails to delete the security group or the subnets. Wait for AWS to remove them and run it again ([provider issue #46569](https://github.com/hashicorp/terraform-provider-aws/issues/46569)).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.25, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| artifact_type | Artifact type: container (ECR image) or code (S3 Python package) | `string` | `"container"` | no |
| code_entry_point | Entry point files for code artifact | `list(string)` | <pre>[<br/>  "main.py"<br/>]</pre> | no |
| code_runtime | Python runtime version for code artifact | `string` | `"PYTHON_3_12"` | no |
| code_s3_bucket | S3 bucket containing agent code (required when artifact_type = code) | `string` | `null` | no |
| code_s3_prefix | S3 prefix for agent code | `string` | `null` | no |
| code_s3_version_id | S3 object version ID for agent code | `string` | `null` | no |
| container_uri | ECR image URI (required when artifact_type = container) | `string` | `null` | no |
| create_endpoint | Create an additional named runtime endpoint | `bool` | `false` | no |
| description | Description of the AgentCore runtime | `string` | `null` | no |
| enable_jwt_auth | Enable JWT authorizer for inbound requests (overrides tier default) | `bool` | `null` | no |
| endpoint_name | Name for the additional runtime endpoint | `string` | `null` | no |
| environment_variables | Environment variables for the runtime (max 50) | `map(string)` | `{}` | no |
| execution_role_arn | ARN of an existing IAM execution role (creates one if null) | `string` | `null` | no |
| idle_session_timeout | Idle session timeout in seconds (overrides tier default) | `number` | `null` | no |
| jwt_allowed_audience | List of allowed JWT audiences | `list(string)` | `[]` | no |
| jwt_allowed_clients | List of allowed JWT client IDs | `list(string)` | `[]` | no |
| jwt_allowed_scopes | List of allowed JWT scopes | `list(string)` | `[]` | no |
| jwt_discovery_url | OIDC discovery URL for JWT auth (required when enable_jwt_auth = true) | `string` | `null` | no |
| max_lifetime | Maximum session lifetime in seconds (overrides tier default) | `number` | `null` | no |
| model_arns | ARNs of the Bedrock models and inference profiles that the agent may call. An inference profile also needs the model ARN of each region it uses. When null, every model | `list(string)` | `null` | no |
| network_mode | Network mode: PUBLIC or VPC (overrides tier default) | `string` | `null` | no |
| server_protocol | Server protocol: HTTP, MCP, or A2A (overrides tier default) | `string` | `null` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |
| vpc_security_group_ids | List of security group IDs for VPC mode | `list(string)` | `[]` | no |
| vpc_subnet_ids | List of subnet IDs for VPC mode | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | AgentCore runtime ARN |
| config | Resolved configuration for this AgentCore runtime |
| id | AgentCore runtime ID |
| name | AgentCore runtime name |
<!-- END_TF_DOCS -->
