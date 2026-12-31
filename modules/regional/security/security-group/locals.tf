# =============================================================================
# Security Group Module - Locals (Tier Resolution & Presets)
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Tier Defaults
  # ---------------------------------------------------------------------------
  tier_defaults = {
    basic = {
      allow_all_egress = true
    }
    starter = {
      allow_all_egress = true
    }
    standard = {
      allow_all_egress = true
    }
    enterprise = {
      allow_all_egress = true # Can be overridden per SG
    }
  }

  defaults = {
    allow_all_egress = true
  }

  tier_config = var.tier != null ? local.tier_defaults[var.tier] : local.defaults

  # ---------------------------------------------------------------------------
  # Resolved Configuration
  # ---------------------------------------------------------------------------
  allow_all_egress = coalesce(var.allow_all_egress, local.tier_config.allow_all_egress)

  # ---------------------------------------------------------------------------
  # Naming
  # ---------------------------------------------------------------------------
  name_prefix = "${var.name}-${var.environment}"
  sg_name     = "${local.name_prefix}-${var.type}-sg"

  description = coalesce(
    var.description,
    var.type == "alb" ? "Security group for Application Load Balancer" :
    var.type == "web" ? "Security group for web servers" :
    var.type == "app" ? "Security group for application servers" :
    var.type == "database" ? "Security group for database" :
    var.type == "cache" ? "Security group for cache cluster" :
    var.type == "bastion" ? "Security group for bastion host" :
    "Custom security group"
  )

  # ---------------------------------------------------------------------------
  # Database Port Mapping
  # ---------------------------------------------------------------------------
  database_ports = {
    postgresql = 5432
    mysql      = 3306
    redis      = 6379
  }

  database_port = local.database_ports[var.database_engine]

  # ---------------------------------------------------------------------------
  # Preset Ingress Rules
  # ---------------------------------------------------------------------------

  # ALB: HTTP/HTTPS from anywhere (or specified CIDRs)
  alb_ingress = var.type == "alb" ? [
    {
      description      = "HTTP from allowed CIDRs"
      from_port        = 80
      to_port          = 80
      protocol         = "tcp"
      cidr_blocks      = coalesce(var.allowed_cidr_blocks, ["0.0.0.0/0"])
      ipv6_cidr_blocks = []
      source_sg_id     = null
      self             = false
    },
    {
      description      = "HTTPS from allowed CIDRs"
      from_port        = 443
      to_port          = 443
      protocol         = "tcp"
      cidr_blocks      = coalesce(var.allowed_cidr_blocks, ["0.0.0.0/0"])
      ipv6_cidr_blocks = []
      source_sg_id     = null
      self             = false
    }
  ] : []

  # Web: HTTP/HTTPS + app port from source SGs (typically ALB)
  web_ingress = var.type == "web" ? flatten([
    [for sg_id in var.source_security_group_ids : {
      description      = "HTTP from source SG"
      from_port        = 80
      to_port          = 80
      protocol         = "tcp"
      cidr_blocks      = []
      ipv6_cidr_blocks = []
      source_sg_id     = sg_id
      self             = false
    }],
    [for sg_id in var.source_security_group_ids : {
      description      = "HTTPS from source SG"
      from_port        = 443
      to_port          = 443
      protocol         = "tcp"
      cidr_blocks      = []
      ipv6_cidr_blocks = []
      source_sg_id     = sg_id
      self             = false
    }],
    [for sg_id in var.source_security_group_ids : {
      description      = "App port from source SG"
      from_port        = var.app_port
      to_port          = var.app_port
      protocol         = "tcp"
      cidr_blocks      = []
      ipv6_cidr_blocks = []
      source_sg_id     = sg_id
      self             = false
    }]
  ]) : []

  # App: App port from source SGs
  app_ingress = var.type == "app" ? [
    for sg_id in var.source_security_group_ids : {
      description      = "App port from source SG"
      from_port        = var.app_port
      to_port          = var.app_port
      protocol         = "tcp"
      cidr_blocks      = []
      ipv6_cidr_blocks = []
      source_sg_id     = sg_id
      self             = false
    }
  ] : []

  # Database: Database port from source SGs
  database_ingress = var.type == "database" ? [
    for sg_id in var.source_security_group_ids : {
      description      = "${var.database_engine} from source SG"
      from_port        = local.database_port
      to_port          = local.database_port
      protocol         = "tcp"
      cidr_blocks      = []
      ipv6_cidr_blocks = []
      source_sg_id     = sg_id
      self             = false
    }
  ] : []

  # Cache: Redis port from source SGs
  cache_ingress = var.type == "cache" ? [
    for sg_id in var.source_security_group_ids : {
      description      = "Redis from source SG"
      from_port        = 6379
      to_port          = 6379
      protocol         = "tcp"
      cidr_blocks      = []
      ipv6_cidr_blocks = []
      source_sg_id     = sg_id
      self             = false
    }
  ] : []

  # Bastion: SSH from allowed CIDRs
  bastion_ingress = var.type == "bastion" && try(length(var.allowed_cidr_blocks) > 0, false) ? [
    {
      description      = "SSH from allowed CIDRs"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = var.allowed_cidr_blocks
      ipv6_cidr_blocks = []
      source_sg_id     = null
      self             = false
    }
  ] : []

  # Custom: User-provided rules
  custom_ingress = var.type == "custom" || length(var.ingress_rules) > 0 ? [
    for rule in var.ingress_rules : {
      description      = rule.description
      from_port        = rule.from_port
      to_port          = rule.to_port
      protocol         = rule.protocol
      cidr_blocks      = rule.cidr_blocks
      ipv6_cidr_blocks = rule.ipv6_cidr_blocks
      source_sg_id     = rule.source_security_group_id
      self             = rule.self
    }
  ] : []

  # Combined ingress rules
  all_ingress_rules = concat(
    local.alb_ingress,
    local.web_ingress,
    local.app_ingress,
    local.database_ingress,
    local.cache_ingress,
    local.bastion_ingress,
    local.custom_ingress
  )

  # ---------------------------------------------------------------------------
  # Egress Rules
  # ---------------------------------------------------------------------------

  # Use custom egress if provided, otherwise default based on allow_all_egress
  use_custom_egress = var.egress_rules != null

  default_egress = local.allow_all_egress && !local.use_custom_egress ? [
    {
      description      = "Allow all outbound traffic"
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      cidr_blocks      = var.egress_cidr_blocks
      ipv6_cidr_blocks = []
      dest_sg_id       = null
    }
  ] : []

  custom_egress = local.use_custom_egress ? [
    for rule in var.egress_rules : {
      description      = rule.description
      from_port        = rule.from_port
      to_port          = rule.to_port
      protocol         = rule.protocol
      cidr_blocks      = rule.cidr_blocks
      ipv6_cidr_blocks = rule.ipv6_cidr_blocks
      dest_sg_id       = rule.destination_security_group_id
    }
  ] : []

  all_egress_rules = local.use_custom_egress ? local.custom_egress : local.default_egress

  # ---------------------------------------------------------------------------
  # Tags
  # ---------------------------------------------------------------------------
  default_tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "security-group"
    Tier        = var.tier != null ? var.tier : "custom"
    Type        = var.type
  }

  tags = merge(local.default_tags, var.tags)
}
