# =============================================================================
# Config Rules Module - Locals (Tier Resolution)
# =============================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  # ---------------------------------------------------------------------------
  # Rule Definitions
  # ---------------------------------------------------------------------------
  core_rules = [
    {
      name              = "s3-bucket-versioning-enabled"
      source_identifier = "S3_BUCKET_VERSIONING_ENABLED"
    },
    {
      name              = "root-account-mfa-enabled"
      source_identifier = "ROOT_ACCOUNT_MFA_ENABLED"
    },
    {
      name              = "encrypted-volumes"
      source_identifier = "ENCRYPTED_VOLUMES"
    },
  ]

  standard_rules = concat(local.core_rules, [
    {
      name              = "iam-password-policy"
      source_identifier = "IAM_PASSWORD_POLICY"
    },
    {
      name              = "rds-instance-public-access-check"
      source_identifier = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
    },
    {
      name              = "restricted-ssh"
      source_identifier = "INCOMING_SSH_DISABLED"
    },
    {
      name              = "cloudtrail-enabled"
      source_identifier = "CLOUD_TRAIL_ENABLED"
    },
    {
      name              = "multi-region-cloudtrail-enabled"
      source_identifier = "MULTI_REGION_CLOUD_TRAIL_ENABLED"
    },
  ])

  enterprise_rules = concat(local.standard_rules, [
    {
      name              = "s3-bucket-public-read-prohibited"
      source_identifier = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
    },
    {
      name              = "s3-bucket-public-write-prohibited"
      source_identifier = "S3_BUCKET_PUBLIC_WRITE_PROHIBITED"
    },
    {
      name              = "s3-bucket-ssl-requests-only"
      source_identifier = "S3_BUCKET_SSL_REQUESTS_ONLY"
    },
    {
      name              = "rds-storage-encrypted"
      source_identifier = "RDS_STORAGE_ENCRYPTED"
    },
    {
      name              = "guardduty-enabled-centralized"
      source_identifier = "GUARDDUTY_ENABLED_CENTRALIZED"
    },
    {
      name              = "securityhub-enabled"
      source_identifier = "SECURITYHUB_ENABLED"
    },
    {
      name              = "iam-user-mfa-enabled"
      source_identifier = "IAM_USER_MFA_ENABLED"
    },
    {
      name              = "vpc-flow-logs-enabled"
      source_identifier = "VPC_FLOW_LOGS_ENABLED"
    },
  ])

  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      delivery_frequency = "TwentyFour_Hours"
      managed_rules      = local.core_rules
    }
    starter = {
      delivery_frequency = "TwentyFour_Hours"
      managed_rules      = local.core_rules
    }
    standard = {
      delivery_frequency = "Six_Hours"
      managed_rules      = local.standard_rules
    }
    enterprise = {
      delivery_frequency = "One_Hour"
      managed_rules      = local.enterprise_rules
    }
  }

  defaults    = local.tier_defaults.standard
  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  delivery_frequency = coalesce(var.delivery_frequency, local.tier_config.delivery_frequency)

  # Resolve managed rules: use provided or tier defaults
  resolved_rules = var.managed_rules != null ? var.managed_rules : [
    for rule in local.tier_config.managed_rules : {
      name                        = rule.name
      source_identifier           = rule.source_identifier
      input_parameters            = null
      maximum_execution_frequency = null
    }
  ]

  # Convert to map for for_each
  rules_map = { for rule in local.resolved_rules : rule.name => rule }

  # IAM
  account_id   = data.aws_caller_identity.current.account_id
  region       = data.aws_region.current.region
  partition    = data.aws_partition.current.partition
  iam_role_arn = var.create_iam_role ? aws_iam_role.config[0].arn : var.iam_role_arn

  # S3
  create_s3_bucket     = var.create_s3_bucket || var.s3_bucket_name == null
  bucket_name          = "${var.name}-${var.environment}-config-${local.account_id}"
  resolved_bucket_name = local.create_s3_bucket ? aws_s3_bucket.config[0].id : var.s3_bucket_name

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
    Module      = "config-rules"
    Tier        = var.tier != null ? var.tier : "custom"
  }

  tags = merge(local.default_tags, var.tags)
}
