# =============================================================================
# DynamoDB Module - Main Resources
# =============================================================================

# -----------------------------------------------------------------------------
# DynamoDB Table
# -----------------------------------------------------------------------------

resource "aws_dynamodb_table" "this" {
  name         = local.table_name
  billing_mode = local.billing_mode
  table_class  = var.table_class

  hash_key  = var.hash_key
  range_key = var.range_key

  read_capacity  = local.read_capacity
  write_capacity = local.write_capacity

  # Attribute definitions
  dynamic "attribute" {
    for_each = local.all_attributes
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  # Point-in-time recovery
  point_in_time_recovery {
    enabled = local.enable_pitr
  }

  # Server-side encryption
  dynamic "server_side_encryption" {
    for_each = local.sse_enabled ? [1] : []
    content {
      enabled     = true
      kms_key_arn = local.sse_kms_key_id
    }
  }

  # TTL
  dynamic "ttl" {
    for_each = var.ttl_attribute != null ? [1] : []
    content {
      attribute_name = var.ttl_attribute
      enabled        = true
    }
  }

  # Streams
  stream_enabled   = var.stream_enabled
  stream_view_type = var.stream_enabled ? var.stream_view_type : null

  # Local secondary indexes
  dynamic "local_secondary_index" {
    for_each = var.local_secondary_indexes
    content {
      name            = local_secondary_index.value.name
      range_key       = local_secondary_index.value.range_key
      projection_type = local_secondary_index.value.projection_type

      non_key_attributes = local_secondary_index.value.projection_type == "INCLUDE" ? local_secondary_index.value.non_key_attributes : null
    }
  }

  # Global table replicas (enterprise)
  dynamic "replica" {
    for_each = toset(var.replicas)
    content {
      region_name = replica.value
    }
  }

  tags = merge(local.tags, {
    Name = local.table_name
  })

  lifecycle {
    ignore_changes = [
      read_capacity,
      write_capacity,
    ]
  }
}

# -----------------------------------------------------------------------------
# Global Secondary Indexes
# -----------------------------------------------------------------------------
# Separate from the table so that auto scaling can change the capacity of an
# index without Terraform setting it back.

resource "aws_dynamodb_global_secondary_index" "this" {
  for_each = { for index in var.global_secondary_indexes : index.name => index }

  table_name = aws_dynamodb_table.this.name
  index_name = each.key

  key_schema {
    attribute_name = each.value.hash_key
    attribute_type = each.value.hash_key_type
    key_type       = "HASH"
  }

  dynamic "key_schema" {
    for_each = each.value.range_key != null ? [1] : []
    content {
      attribute_name = each.value.range_key
      attribute_type = each.value.range_key_type
      key_type       = "RANGE"
    }
  }

  projection {
    projection_type    = each.value.projection_type
    non_key_attributes = each.value.projection_type == "INCLUDE" ? each.value.non_key_attributes : null
  }

  dynamic "provisioned_throughput" {
    for_each = local.billing_mode == "PROVISIONED" ? [1] : []
    content {
      read_capacity_units  = local.read_capacity
      write_capacity_units = local.write_capacity
    }
  }

  lifecycle {
    ignore_changes = [provisioned_throughput]
  }
}

# -----------------------------------------------------------------------------
# Auto Scaling - Read Capacity
# -----------------------------------------------------------------------------

resource "aws_appautoscaling_target" "read" {
  count = local.autoscaling_enabled ? 1 : 0

  max_capacity       = local.autoscaling_max_read
  min_capacity       = local.autoscaling_min_read
  resource_id        = "table/${aws_dynamodb_table.this.name}"
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "read" {
  count = local.autoscaling_enabled ? 1 : 0

  name               = "${local.name_prefix}-read-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.read[0].resource_id
  scalable_dimension = aws_appautoscaling_target.read[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.read[0].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }

    target_value = var.autoscaling_target_value
  }
}

# -----------------------------------------------------------------------------
# Auto Scaling - Write Capacity
# -----------------------------------------------------------------------------

resource "aws_appautoscaling_target" "write" {
  count = local.autoscaling_enabled ? 1 : 0

  max_capacity       = local.autoscaling_max_write
  min_capacity       = local.autoscaling_min_write
  resource_id        = "table/${aws_dynamodb_table.this.name}"
  scalable_dimension = "dynamodb:table:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "write" {
  count = local.autoscaling_enabled ? 1 : 0

  name               = "${local.name_prefix}-write-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.write[0].resource_id
  scalable_dimension = aws_appautoscaling_target.write[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.write[0].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }

    target_value = var.autoscaling_target_value
  }
}

# -----------------------------------------------------------------------------
# Auto Scaling - Global Secondary Indexes
# -----------------------------------------------------------------------------
# An index short of write capacity throttles the writes of the whole table.

resource "aws_appautoscaling_target" "index" {
  for_each = local.index_autoscaling

  max_capacity       = each.value.max
  min_capacity       = each.value.min
  resource_id        = "table/${aws_dynamodb_table.this.name}/index/${aws_dynamodb_global_secondary_index.this[each.value.index].index_name}"
  scalable_dimension = "dynamodb:index:${each.value.capacity}CapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "index" {
  for_each = local.index_autoscaling

  name               = "${local.name_prefix}-${each.value.index}-${lower(each.value.capacity)}-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.index[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.index[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.index[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDB${each.value.capacity}CapacityUtilization"
    }

    target_value = var.autoscaling_target_value
  }
}
