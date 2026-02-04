# =============================================================================
# ACM Certificate Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Certificate
# -----------------------------------------------------------------------------

resource "aws_acm_certificate" "this" {
  domain_name               = var.domain_name
  subject_alternative_names = local.all_sans
  validation_method         = var.validation_method

  options {
    certificate_transparency_logging_preference = var.transparency_logging_enabled ? "ENABLED" : "DISABLED"
  }

  tags = merge(local.tags, {
    Name = "${var.name}-${var.environment}"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# DNS Validation Records
# -----------------------------------------------------------------------------

resource "aws_route53_record" "validation" {
  for_each = local.validate_dns ? {
    for dvo in aws_acm_certificate.this.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}

  zone_id         = var.zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = 60
  records         = [each.value.record]
  allow_overwrite = true
}

# -----------------------------------------------------------------------------
# Certificate Validation
# -----------------------------------------------------------------------------

resource "aws_acm_certificate_validation" "this" {
  count = var.wait_for_validation ? 1 : 0

  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = local.validate_dns ? [for record in aws_route53_record.validation : record.fqdn] : []

  timeouts {
    create = var.validation_timeout
  }
}
