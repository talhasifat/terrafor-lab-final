resource "aws_s3_bucket" "app" {
  bucket        = local.resource_names.app_bucket
  force_destroy = false
  tags          = local.common_tags
}

resource "aws_s3_bucket_ownership_controls" "app" {
  bucket = aws_s3_bucket.app.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "app" {
  bucket                  = aws_s3_bucket.app.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app" {
  bucket = aws_s3_bucket.app.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "app" {
  bucket = aws_s3_bucket.app.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "app" {
  count  = var.enable_lifecycle_rule ? 1 : 0
  bucket = aws_s3_bucket.app.id

  dynamic "rule" {
    for_each = var.enable_lifecycle_rule ? [local.resource_names.lifecycle_rule] : []

    content {
      id     = rule.value
      status = "Enabled"

      filter {}

      expiration {
        days = var.lifecycle_expiration_days
      }
    }
  }
}
