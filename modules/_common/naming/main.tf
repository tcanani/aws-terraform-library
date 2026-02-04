# =============================================================================
# Common Naming Module
# =============================================================================
# Standardizes resource naming across the library.
# Pattern: {project}-{environment}-{resource}-{suffix}
# =============================================================================

locals {
  # Base prefix for all resources
  prefix = "${var.project_name}-${var.environment}"

  # Common resource names
  names = {
    vpc              = "${local.prefix}-vpc"
    subnet_public    = "${local.prefix}-public"
    subnet_private   = "${local.prefix}-private"
    subnet_data      = "${local.prefix}-data"
    nat_gateway      = "${local.prefix}-nat"
    internet_gateway = "${local.prefix}-igw"
    route_table      = "${local.prefix}-rt"
    security_group   = "${local.prefix}-sg"
    alb              = "${local.prefix}-alb"
    target_group     = "${local.prefix}-tg"
    asg              = "${local.prefix}-asg"
    launch_template  = "${local.prefix}-lt"
    rds_cluster      = "${local.prefix}-aurora"
    redis            = "${local.prefix}-redis"
    s3_bucket        = "${local.prefix}-${var.s3_suffix}"
    kms_key          = "${local.prefix}-key"
    secret           = "${local.prefix}-secret"
    log_group        = "/${local.prefix}"
    cloudfront       = "${local.prefix}-cdn"
    waf              = "${local.prefix}-waf"
    backup_vault     = "${local.prefix}-backup"
  }
}
