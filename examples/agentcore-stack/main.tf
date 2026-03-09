# =============================================================================
# AgentCore Stack Example
# =============================================================================
# Deploys an AI agent with memory on Amazon Bedrock AgentCore.
# Uses the agentcore-stack composition (runtime + memory).
# =============================================================================

provider "aws" {
  region = var.aws_region
}

# -----------------------------------------------------------------------------
# AgentCore Stack
# -----------------------------------------------------------------------------

module "agent" {
  source = "../../compositions/agentcore-stack"

  name        = var.name
  environment = var.environment
  tier        = "starter"

  artifact_type = "container"
  container_uri = var.container_uri

  # Memory enabled by default — agent retains context across sessions
  # Gateway disabled by default — enable with create_gateway = true

  runtime_environment_variables = {
    MODEL_ID  = "anthropic.claude-sonnet-4-20250514"
    LOG_LEVEL = "INFO"
  }
}
