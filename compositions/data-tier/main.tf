# =============================================================================
# Data Tier Composition - Main
# =============================================================================
# Combines: RDS Aurora, ElastiCache Redis, Secrets Manager
# =============================================================================

# -----------------------------------------------------------------------------
# RDS Aurora Database
# -----------------------------------------------------------------------------

module "database" {
  source  = "app.terraform.io/canani/module-rds-aurora/aws"
  version = "~> 1.0"
  count  = var.create_database ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  subnet_ids         = var.data_subnet_ids
  security_group_ids = [var.database_security_group_id]

  engine        = var.database_engine
  database_name = var.database_name

  master_username = var.database_master_username
  master_password = var.database_master_password

  # Mode: serverless or provisioned
  engine_mode    = local.database_serverless ? "serverless" : "provisioned"
  instance_class = var.database_instance_class
  instance_count = local.database_instance_count

  # Protection
  deletion_protection = local.database_deletion_protection

  # Encryption
  kms_key_id = var.database_kms_key_id

  tags = local.tags
}

# -----------------------------------------------------------------------------
# ElastiCache Redis
# -----------------------------------------------------------------------------

module "cache" {
  source  = "app.terraform.io/canani/module-elasticache-redis/aws"
  version = "~> 1.0"
  count  = var.create_cache ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  subnet_ids         = var.data_subnet_ids
  security_group_ids = var.cache_security_group_id != null ? [var.cache_security_group_id] : [var.database_security_group_id]

  # Node configuration
  node_type            = var.cache_node_type
  cluster_mode_enabled = local.cache_cluster_mode

  # Encryption
  kms_key_id = var.cache_kms_key_id

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Secrets Manager - Database Credentials
# -----------------------------------------------------------------------------

module "database_secret" {
  source  = "app.terraform.io/canani/module-secrets-manager/aws"
  version = "~> 1.0"
  count  = var.create_database && var.create_secrets ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  secret_suffix = "database-credentials"
  description   = "Database credentials for ${var.name}"

  # RDS keeps the password in its own secret, and rotates it there
  secret_string = jsonencode(merge({
    engine   = var.database_engine == "aurora-postgresql" ? "postgres" : "mysql"
    host     = module.database[0].endpoint
    port     = module.database[0].port
    dbname   = module.database[0].database_name
    username = module.database[0].master_username
    }, var.database_master_password == null ? tomap({ password_secret_arn = module.database[0].master_user_secret_arn }) : tomap({ password = module.database[0].master_password })
  ))

  kms_key_id = var.secrets_kms_key_id

  tags = local.tags
}

# -----------------------------------------------------------------------------
# Secrets Manager - Cache Credentials
# -----------------------------------------------------------------------------

module "cache_secret" {
  source  = "app.terraform.io/canani/module-secrets-manager/aws"
  version = "~> 1.0"
  count  = var.create_cache && var.create_secrets ? 1 : 0

  name        = var.name
  environment = var.environment
  tier        = var.tier

  secret_suffix = "cache-credentials"
  description   = "Cache credentials for ${var.name}"

  secret_string = jsonencode({
    host       = module.cache[0].primary_endpoint_address
    port       = module.cache[0].port
    auth_token = module.cache[0].auth_token
    endpoint   = module.cache[0].endpoint
  })

  kms_key_id = var.secrets_kms_key_id

  tags = local.tags
}
