resource "aws_dynamodb_table" "config" {
  count        = var.enable_dynamodb ? 1 : 0
  name         = local.resource_names.config_table
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  deletion_protection_enabled = var.prevent_destroy
  tags                        = local.common_tags
}
