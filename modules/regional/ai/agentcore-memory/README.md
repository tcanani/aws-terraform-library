# AgentCore Memory Module

Long-term memory for AI agents on Amazon Bedrock AgentCore: facts, user preferences and conversation summaries.

## Resources created

- `aws_bedrockagentcore_memory` — Memory store with configurable expiry
- `aws_bedrockagentcore_memory_strategy` — One per extraction strategy
- `aws_iam_role` + `aws_iam_role_policy` — Execution role (when `create_role` is true)

## Usage

```hcl
module "agentcore_memory" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/ai/agentcore-memory?ref=main"

  name        = "my-agent"
  environment = "production"
  tier        = "standard"
}
```

With your own strategies:

```hcl
module "agentcore_memory" {
  source = "git::https://github.com/tcanani/aws-terraform-library.git//modules/regional/ai/agentcore-memory?ref=main"

  name        = "my-agent"
  environment = "production"

  event_expiry_duration = 90
  encryption_key_arn    = module.kms.arn

  strategies = {
    semantic = {
      type        = "SEMANTIC"
      description = "Extract technical facts"
      namespaces  = ["default"]
    }
    episodes = {
      type                  = "EPISODIC"
      description           = "What the agent tried and how it went"
      namespaces            = ["/episodes/{actorId}/{sessionId}"]
      reflection_namespaces = ["/episodes/{actorId}"]
    }
    custom_extraction = {
      type       = "CUSTOM"
      namespaces = ["/code/{actorId}"]
      configuration = {
        type = "SEMANTIC_OVERRIDE"
        extraction = {
          model_id         = "amazon.nova-lite-v1:0"
          append_to_prompt = "Focus on code patterns and architecture decisions."
        }
      }
    }
  }
}
```

## Tier Defaults

| Setting | Basic | Starter | Standard | Enterprise |
|---------|-------|---------|----------|------------|
| Expiry | 30 days | 30 days | 90 days | 365 days |
| Strategies | SEMANTIC | SEMANTIC + SUMMARIZATION | + USER_PREFERENCE | + USER_PREFERENCE |

## Strategy Types

| Type | Description | Limit |
|------|-----------|--------|
| SEMANTIC | Extracts facts and knowledge | 1 per memory |
| SUMMARIZATION | Running summary of each session | 1 per memory |
| USER_PREFERENCE | Preferences and style of each user | 1 per memory |
| EPISODIC | Whole interactions, with what worked and what did not | 1 per memory |
| CUSTOM | Your own models and prompts | Several, up to 6 strategies in total |

## Known Limitations

- At most 6 strategies per memory
- Changing `encryption_key_arn` replaces the memory and loses its contents

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.14.0 |
| aws | >= 6.58, < 7.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name (dev/staging/production) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| description | Description of the AgentCore memory | `string` | `null` | no |
| encryption_key_arn | KMS key ARN for encryption (ForceNew - cannot be changed after creation) | `string` | `null` | no |
| event_expiry_duration | Days to expire events, 3-365 (overrides tier default) | `number` | `null` | no |
| execution_role_arn | ARN of an existing IAM execution role (creates one if null) | `string` | `null` | no |
| strategies | Map of memory strategies. When empty, tier defaults are used. Max 6 strategies per memory. | <pre>map(object({<br/>    type                  = string # SEMANTIC, SUMMARIZATION, USER_PREFERENCE, EPISODIC, CUSTOM<br/>    description           = optional(string)<br/>    namespaces            = list(string)           # exactly one, such as "/facts/{actorId}"<br/>    reflection_namespaces = optional(list(string)) # only for EPISODIC<br/>    configuration = optional(object({<br/>      type = string # SEMANTIC_OVERRIDE, SUMMARY_OVERRIDE, USER_PREFERENCE_OVERRIDE, EPISODIC_OVERRIDE<br/>      extraction = optional(object({<br/>        model_id         = string<br/>        append_to_prompt = string<br/>      }))<br/>      consolidation = optional(object({<br/>        model_id         = string<br/>        append_to_prompt = string<br/>      }))<br/>      reflection = optional(object({<br/>        model_id         = string<br/>        append_to_prompt = string<br/>        namespaces       = list(string)<br/>      }))<br/>    }))<br/>  }))</pre> | `{}` | no |
| tags | Additional tags for resources | `map(string)` | `{}` | no |
| tier | Preset tier (basic/starter/standard/enterprise) or null for custom | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | AgentCore memory ARN |
| config | Resolved configuration for this AgentCore memory |
| id | AgentCore memory ID |
| name | AgentCore memory name |
<!-- END_TF_DOCS -->
