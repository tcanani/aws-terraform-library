# =============================================================================
# VPC Endpoints Module - Locals (Tier Resolution)
# =============================================================================

data "aws_region" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      gateway_endpoints   = ["s3", "dynamodb"]
      interface_endpoints = []
    }
    starter = {
      gateway_endpoints   = ["s3", "dynamodb"]
      interface_endpoints = []
    }
    standard = {
      gateway_endpoints   = ["s3", "dynamodb"]
      interface_endpoints = ["ecr.api", "ecr.dkr", "logs", "secretsmanager", "ssm"]
    }
    enterprise = {
      gateway_endpoints = ["s3", "dynamodb"]
      interface_endpoints = [
        "ecr.api",
        "ecr.dkr",
        "ecs",
        "ecs-agent",
        "ecs-telemetry",
        "logs",
        "secretsmanager",
        "ssm",
        "ssmmessages",
        "ec2messages",
        "kms",
        "sts",
        "monitoring"
      ]
    }
  }

  defaults = {
    gateway_endpoints   = ["s3", "dynamodb"]
    interface_endpoints = []
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  gateway_endpoints   = coalesce(var.gateway_endpoints, local.tier_config.gateway_endpoints)
  interface_endpoints = coalesce(var.interface_endpoints, local.tier_config.interface_endpoints)

  region = data.aws_region.current.region

  # Build full service names for gateway endpoints
  gateway_endpoint_services = {
    for ep in local.gateway_endpoints : ep => "com.amazonaws.${local.region}.${ep}"
  }

  # Build full service names for interface endpoints
  interface_endpoint_services = {
    for ep in local.interface_endpoints : ep => "com.amazonaws.${local.region}.${ep}"
  }

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "vpc-endpoints"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
