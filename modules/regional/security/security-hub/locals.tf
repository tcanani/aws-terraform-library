# =============================================================================
# Security Hub Module - Locals (Tier Resolution)
# =============================================================================

data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Standard ARN Builder
  # ---------------------------------------------------------------------------
  partition = data.aws_partition.current.partition
  region    = data.aws_region.current.region

  standard_arns = {
    aws_foundational = "arn:${local.partition}:securityhub:${local.region}::standards/aws-foundational-security-best-practices/v/1.0.0"
    cis_benchmark    = "arn:${local.partition}:securityhub:${local.region}::standards/cis-aws-foundations-benchmark/v/5.0.0"
    pci_dss          = "arn:${local.partition}:securityhub:${local.region}::standards/pci-dss/v/3.2.1"
  }

  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      standards = [
        local.standard_arns.aws_foundational,
      ]
      enable_finding_aggregator = false
    }
    starter = {
      standards = [
        local.standard_arns.aws_foundational,
      ]
      enable_finding_aggregator = false
    }
    standard = {
      standards = [
        local.standard_arns.aws_foundational,
        local.standard_arns.cis_benchmark,
      ]
      enable_finding_aggregator = false
    }
    enterprise = {
      standards = [
        local.standard_arns.aws_foundational,
        local.standard_arns.cis_benchmark,
        local.standard_arns.pci_dss,
      ]
      enable_finding_aggregator = true
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  standards                 = var.standards != null ? var.standards : local.tier_config.standards
  enable_finding_aggregator = coalesce(var.enable_finding_aggregator, local.tier_config.enable_finding_aggregator)

  # Convert standards list to a map for for_each
  standards_map = { for idx, arn in local.standards : "standard-${idx}" => arn }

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
    Module      = "security-hub"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
