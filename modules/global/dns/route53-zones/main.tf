# =============================================================================
# Route 53 Zones Module - Main
# =============================================================================

# -----------------------------------------------------------------------------
# Public Hosted Zones
# -----------------------------------------------------------------------------

resource "aws_route53_zone" "public" {
  for_each = var.public_zones

  name    = each.key
  comment = each.value.comment != null ? each.value.comment : "Public zone for ${each.key} managed by Terraform"

  tags = merge(local.tags, {
    Name       = each.key
    ZoneType   = "public"
    NamePrefix = local.name_prefix
  })
}

# -----------------------------------------------------------------------------
# Private Hosted Zones
# -----------------------------------------------------------------------------

resource "aws_route53_zone" "private" {
  for_each = var.private_zones

  name    = each.key
  comment = each.value.comment != null ? each.value.comment : "Private zone for ${each.key} managed by Terraform"

  dynamic "vpc" {
    for_each = each.value.vpc_ids
    content {
      vpc_id = vpc.value
    }
  }

  tags = merge(local.tags, {
    Name       = each.key
    ZoneType   = "private"
    NamePrefix = local.name_prefix
  })
}

# -----------------------------------------------------------------------------
# Query Logging - CloudWatch Log Group
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "query_log" {
  for_each = local.enable_query_logging ? var.public_zones : {}

  name              = "/aws/route53/${local.name_prefix}-${replace(each.key, ".", "-")}"
  retention_in_days = local.query_log_retention_days

  tags = merge(local.tags, {
    Name     = "/aws/route53/${local.name_prefix}-${replace(each.key, ".", "-")}"
    ZoneName = each.key
  })
}

# -----------------------------------------------------------------------------
# Query Logging - Log Resource Policy
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "query_log" {
  count = local.enable_query_logging && length(var.public_zones) > 0 ? 1 : 0

  statement {
    sid    = "Route53QueryLogging"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["route53.amazonaws.com"]
    }

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["arn:aws:logs:*:*:log-group:/aws/route53/*:*"]
  }
}

resource "aws_cloudwatch_log_resource_policy" "query_log" {
  count = local.enable_query_logging && length(var.public_zones) > 0 ? 1 : 0

  policy_document = data.aws_iam_policy_document.query_log[0].json
  policy_name     = "${local.name_prefix}-route53-query-logging"
}

# -----------------------------------------------------------------------------
# Query Logging - Route 53 Query Log
# -----------------------------------------------------------------------------

resource "aws_route53_query_log" "this" {
  for_each = local.enable_query_logging ? var.public_zones : {}

  zone_id                  = aws_route53_zone.public[each.key].zone_id
  cloudwatch_log_group_arn = aws_cloudwatch_log_group.query_log[each.key].arn

  depends_on = [aws_cloudwatch_log_resource_policy.query_log]
}
