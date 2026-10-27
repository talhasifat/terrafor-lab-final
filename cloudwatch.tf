resource "aws_cloudwatch_log_group" "app" {
  for_each = var.enable_cloudwatch_logs ? var.log_groups : {}

  name              = "${local.resource_names.log_group_prefix}/${each.key}"
  retention_in_days = each.value
  tags              = local.common_tags
}
