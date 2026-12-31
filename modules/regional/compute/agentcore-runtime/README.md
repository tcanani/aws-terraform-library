# AgentCore Runtime Module

Serverless runtime para hospedar agentes AI em containers ou código Python no Amazon Bedrock AgentCore.

## Recursos criados

- `aws_bedrockagentcore_agent_runtime` — Runtime serverless com microVM isolada por sessão
- `aws_bedrockagentcore_agent_runtime_endpoint` — Endpoint adicional (opcional)
- `aws_iam_role` + `aws_iam_role_policy` — IAM role de execução (condicional)

## Uso

```hcl
module "agentcore_runtime" {
  source = "../../modules/regional/compute/agentcore-runtime"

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

- **VPC subnet bug (#46569):** Em modo VPC, apenas uma subnet é efetivamente utilizada pela API apesar de múltiplas serem especificadas. ENIs residuais com tag `agentic_ai` podem bloquear `terraform destroy`. Workaround: usar uma única subnet ou remover ENIs manualmente antes de destroy.
- **Requer provider `hashicorp/aws >= 6.25`**
