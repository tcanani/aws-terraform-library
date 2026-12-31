# AgentCore Stack

AI agent with persistent memory on Amazon Bedrock AgentCore.

## What's Included

- AgentCore runtime, running your container with the MCP protocol
- AgentCore memory, extracting facts from the conversations
- IAM roles for both

## Prerequisites

- Terraform >= 1.14.0
- AWS credentials configured
- The container image of the agent in Amazon ECR

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Set the address of your container image

terraform init
terraform plan
terraform apply
```
