data "aws_iam_policy_document" "ec2_assume_role" {
  count = var.enable_iam_role ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "app_access" {
  count = var.enable_iam_role ? 1 : 0

  dynamic "statement" {
    for_each = [
      {
        sid       = "ListApplicationBucket"
        actions   = ["s3:ListBucket"]
        resources = [aws_s3_bucket.app.arn]
      },
      {
        sid       = "ReadWriteApplicationObjects"
        actions   = ["s3:GetObject", "s3:PutObject"]
        resources = ["${aws_s3_bucket.app.arn}/*"]
      },
      {
        sid       = "ReadApplicationParameters"
        actions   = ["ssm:GetParameter", "ssm:GetParameters"]
        resources = ["arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter${local.resource_names.ssm_prefix}/*"]
      }
    ]

    content {
      sid       = statement.value.sid
      effect    = "Allow"
      actions   = statement.value.actions
      resources = statement.value.resources
    }
  }
}

resource "aws_iam_role" "app" {
  count              = var.enable_iam_role ? 1 : 0
  name               = local.resource_names.iam_role
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role[0].json
  tags               = local.common_tags
}

resource "aws_iam_role_policy" "app" {
  count  = var.enable_iam_role ? 1 : 0
  name   = local.resource_names.iam_policy
  role   = aws_iam_role.app[0].id
  policy = data.aws_iam_policy_document.app_access[0].json
}

resource "aws_iam_instance_profile" "app" {
  count = var.enable_ec2_test_instance ? 1 : 0
  name  = local.resource_names.iam_profile
  role  = aws_iam_role.app[0].name
  tags  = local.common_tags
}
