mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      id     = "us-east-1"
      region = "us-east-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  name        = "app"
  environment = "dev"
}

run "tier_strategies_are_used_by_default" {
  command = plan

  variables {
    tier = "standard"
  }

  assert {
    condition     = toset(keys(aws_bedrockagentcore_memory_strategy.this)) == toset(["semantic", "summarization", "user_preference"])
    error_message = "The standard tier has three strategies."
  }

  assert {
    condition     = jsondecode(aws_iam_role.this[0].assume_role_policy).Statement[0].Principal.Service == "bedrock-agentcore.amazonaws.com"
    error_message = "AgentCore assumes the role as bedrock-agentcore.amazonaws.com."
  }
}

run "custom_strategies_replace_the_tier" {
  command = plan

  variables {
    tier = "standard"
    strategies = {
      facts = {
        type       = "SEMANTIC"
        namespaces = ["facts"]
      }
    }
  }

  assert {
    condition     = toset(keys(aws_bedrockagentcore_memory_strategy.this)) == toset(["facts"])
    error_message = "Custom strategies must replace the tier defaults."
  }
}

run "episodic_memory_keeps_its_reflections" {
  command = plan

  variables {
    strategies = {
      episodes = {
        type                  = "EPISODIC"
        namespaces            = ["/episodes/{actorId}/{sessionId}"]
        reflection_namespaces = ["/episodes/{actorId}"]
      }
    }
  }

  assert {
    condition     = one(aws_bedrockagentcore_memory_strategy.this["episodes"].reflection_configuration[0].namespace_templates) == "/episodes/{actorId}"
    error_message = "The reflections must go to the namespace given."
  }

  assert {
    condition     = one(aws_bedrockagentcore_memory_strategy.this["episodes"].namespace_templates) == "/episodes/{actorId}/{sessionId}"
    error_message = "The episodes must go to the namespace given."
  }
}

run "strategy_with_two_namespaces_is_refused" {
  command = plan

  variables {
    strategies = {
      facts = {
        type       = "SEMANTIC"
        namespaces = ["a", "b"]
      }
    }
  }

  expect_failures = [var.strategies]
}
