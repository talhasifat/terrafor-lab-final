locals {
  env_short = {
    dev     = "dev"
    staging = "stg"
    prod    = "prd"
  }

  region_short = {
    us-east-1 = "use1"
    us-east-2 = "use2"
    us-west-2 = "usw2"
  }

  name_prefix = "${var.company}-${var.project}-${local.env_short[var.environment]}-${var.learner_id}"

  resource_names = {
    app_bucket       = "${local.name_prefix}-app-bucket-${local.region_short[var.aws_region]}"
    config_table     = "${local.name_prefix}-config-table-${local.region_short[var.aws_region]}"
    iam_role         = "${local.name_prefix}-app-role-${local.region_short[var.aws_region]}"
    iam_policy       = "${local.name_prefix}-app-policy-${local.region_short[var.aws_region]}"
    iam_profile      = "${local.name_prefix}-app-profile-${local.region_short[var.aws_region]}"
    security_group   = "${local.name_prefix}-app-sg-${local.region_short[var.aws_region]}"
    ec2_instance     = "${local.name_prefix}-test-instance-${local.region_short[var.aws_region]}"
    log_group_prefix = "/${local.name_prefix}-app-logs-${local.region_short[var.aws_region]}"
    ssm_prefix       = "/${local.name_prefix}-app-${local.region_short[var.aws_region]}"
    lifecycle_rule   = "${local.name_prefix}-expire-old-objects"
  }

  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = lookup(var.tags, "Owner", var.learner_id)
  })
}
