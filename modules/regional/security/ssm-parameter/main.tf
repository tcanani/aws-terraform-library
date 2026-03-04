# =============================================================================
# SSM Parameter Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# SSM Parameter
# -----------------------------------------------------------------------------

resource "aws_ssm_parameter" "this" {
  name            = var.parameter_name
  description     = local.description
  type            = local.type
  tier            = local.ssm_tier
  value           = var.value
  key_id          = local.type == "SecureString" ? local.kms_key_id : null
  allowed_pattern = var.allowed_pattern

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-ssm-parameter"
  })
}
