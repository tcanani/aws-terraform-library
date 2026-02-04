output "tags" {
  description = "Merged tags to apply to resources"
  value       = local.tags
}

output "tags_as_list" {
  description = "Tags as list of objects (for ASG propagation)"
  value = [
    for key, value in local.tags : {
      key                 = key
      value               = value
      propagate_at_launch = true
    }
  ]
}
