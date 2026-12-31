# =============================================================================
# Cognito Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Cognito User Pool
# -----------------------------------------------------------------------------

resource "aws_cognito_user_pool" "this" {
  name = "${local.name_prefix}-user-pool"

  mfa_configuration = local.mfa_configuration

  # Threat protection (AUDIT/ENFORCED) is only available on the Plus plan.
  user_pool_tier = local.advanced_security_mode != "OFF" ? "PLUS" : null

  # MFA needs at least one factor. TOTP has no cost and no SMS setup.
  dynamic "software_token_mfa_configuration" {
    for_each = local.mfa_configuration != "OFF" ? [1] : []
    content {
      enabled = true
    }
  }

  # Password policy
  password_policy {
    minimum_length    = local.password_min_length
    require_uppercase = local.password_require_uppercase
    require_lowercase = local.password_require_lowercase
    require_numbers   = local.password_require_numbers
    require_symbols   = local.password_require_symbols
  }

  # Account recovery
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # Auto-verified attributes
  auto_verified_attributes = var.auto_verified_attributes

  # Advanced security
  dynamic "user_pool_add_ons" {
    for_each = local.advanced_security_mode != "OFF" ? [1] : []
    content {
      advanced_security_mode = local.advanced_security_mode
    }
  }

  # Lambda triggers
  dynamic "lambda_config" {
    for_each = length(var.lambda_config) > 0 ? [var.lambda_config] : []
    content {
      pre_sign_up                    = lookup(lambda_config.value, "pre_sign_up", null)
      pre_authentication             = lookup(lambda_config.value, "pre_authentication", null)
      post_authentication            = lookup(lambda_config.value, "post_authentication", null)
      post_confirmation              = lookup(lambda_config.value, "post_confirmation", null)
      pre_token_generation           = lookup(lambda_config.value, "pre_token_generation", null)
      custom_message                 = lookup(lambda_config.value, "custom_message", null)
      define_auth_challenge          = lookup(lambda_config.value, "define_auth_challenge", null)
      create_auth_challenge          = lookup(lambda_config.value, "create_auth_challenge", null)
      verify_auth_challenge_response = lookup(lambda_config.value, "verify_auth_challenge_response", null)
      user_migration                 = lookup(lambda_config.value, "user_migration", null)
    }
  }

  # Custom schema attributes
  dynamic "schema" {
    for_each = var.schema_attributes
    content {
      name                = schema.value.name
      attribute_data_type = schema.value.type
      required            = schema.value.required
      mutable             = schema.value.mutable

      dynamic "string_attribute_constraints" {
        for_each = schema.value.type == "String" ? [1] : []
        content {
          min_length = "0"
          max_length = "2048"
        }
      }

      dynamic "number_attribute_constraints" {
        for_each = schema.value.type == "Number" ? [1] : []
        content {
          min_value = "0"
          max_value = "99999999"
        }
      }
    }
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-user-pool"
  })
}

# -----------------------------------------------------------------------------
# Cognito User Pool Client
# -----------------------------------------------------------------------------

resource "aws_cognito_user_pool_client" "this" {
  name         = "${local.name_prefix}-client"
  user_pool_id = aws_cognito_user_pool.this.id

  generate_secret = var.generate_secret

  # Token validity
  access_token_validity  = var.access_token_validity
  id_token_validity      = var.id_token_validity
  refresh_token_validity = var.refresh_token_validity

  token_validity_units {
    access_token  = "hours"
    id_token      = "hours"
    refresh_token = "days"
  }

  # Auth flows
  explicit_auth_flows = var.explicit_auth_flows

  # OAuth settings
  allowed_oauth_flows                  = var.allowed_oauth_flows
  allowed_oauth_scopes                 = var.allowed_oauth_scopes
  allowed_oauth_flows_user_pool_client = var.allowed_oauth_flows_user_pool_client

  callback_urls = length(var.callback_urls) > 0 ? var.callback_urls : null
  logout_urls   = length(var.logout_urls) > 0 ? var.logout_urls : null

  supported_identity_providers = ["COGNITO"]
}

# -----------------------------------------------------------------------------
# Cognito User Pool Domain (conditional)
# -----------------------------------------------------------------------------

resource "aws_cognito_user_pool_domain" "this" {
  count = var.domain_prefix != null ? 1 : 0

  domain       = var.domain_prefix
  user_pool_id = aws_cognito_user_pool.this.id
}
