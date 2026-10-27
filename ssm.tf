resource "aws_ssm_parameter" "app" {
  for_each = var.enable_ssm_parameters ? var.ssm_parameters : {}

  name        = "${local.resource_names.ssm_prefix}/${each.key}"
  description = "Application configuration managed by Terraform."
  type        = "String"
  tier        = "Standard"
  value       = each.value
  tags        = local.common_tags
}
