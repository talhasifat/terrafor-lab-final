variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "company" {
  description = "Lowercase company or team identifier used in resource names."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.company))
    error_message = "Company must be lowercase and contain only letters, numbers, and single hyphens."
  }
}

variable "project" {
  description = "Lowercase project identifier used in resource names."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.project))
    error_message = "Project must be lowercase and contain only letters, numbers, and single hyphens."
  }
}

variable "learner_id" {
  description = "Learner identifier included in every generated resource name."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.learner_id))
    error_message = "Learner ID must contain lowercase letters and numbers only."
  }
}

variable "aws_region" {
  description = "AWS region for the selected environment."
  type        = string

  validation {
    condition     = contains(["us-east-1", "us-east-2", "us-west-2"], var.aws_region)
    error_message = "AWS region must be one of: us-east-1, us-east-2, us-west-2."
  }
}

variable "tags" {
  description = "Environment-specific resource tags."
  type        = map(string)
  default     = {}

  validation {
    condition = var.environment != "prod" || alltrue([
      for key in ["Owner", "CostCenter", "ManagedBy", "DataClass"] :
      contains(keys(var.tags), key) && trimspace(lookup(var.tags, key, "")) != ""
    ])
    error_message = "Production tags must include non-empty Owner, CostCenter, ManagedBy, and DataClass values."
  }
}

variable "enable_versioning" {
  description = "Enable S3 bucket versioning."
  type        = bool
}

variable "enable_dynamodb" {
  description = "Create the on-demand DynamoDB configuration table."
  type        = bool
}

variable "enable_iam_role" {
  description = "Create the least-privilege application IAM role and policy."
  type        = bool
}

variable "enable_ssm_parameters" {
  description = "Create the configured standard-tier SSM String parameters."
  type        = bool
}

variable "enable_cloudwatch_logs" {
  description = "Create the configured CloudWatch log groups."
  type        = bool
}

variable "enable_lifecycle_rule" {
  description = "Create an S3 lifecycle rule to expire old objects."
  type        = bool
}

variable "lifecycle_expiration_days" {
  description = "Days before S3 objects covered by the lifecycle rule expire."
  type        = number

  validation {
    condition     = var.lifecycle_expiration_days >= 1 && var.lifecycle_expiration_days <= 3650
    error_message = "Lifecycle expiration must be between 1 and 3650 days."
  }
}

variable "prevent_destroy" {
  description = "Production safety setting; also enables DynamoDB deletion protection."
  type        = bool

  validation {
    condition     = var.environment == "prod" ? var.prevent_destroy : !var.prevent_destroy
    error_message = "prevent_destroy must be true only for prod and false for dev and staging."
  }
}

variable "ssm_parameters" {
  description = "Map of standard-tier SSM String parameter names to values."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for key in keys(var.ssm_parameters) : can(regex("^[a-zA-Z0-9_.-]+$", key))])
    error_message = "SSM parameter keys may contain only letters, numbers, underscores, periods, and hyphens."
  }
}

variable "log_groups" {
  description = "Map of CloudWatch log group suffixes to retention days."
  type        = map(number)
  default     = {}

  validation {
    condition = alltrue([
      for days in values(var.log_groups) :
      contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], days)
    ])
    error_message = "Log retention must use a supported CloudWatch retention period."
  }
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach HTTPS on the security group; empty by default."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.allowed_cidr_blocks : can(cidrnetmask(cidr))])
    error_message = "Every allowed CIDR block must be valid IPv4 CIDR notation."
  }
}

variable "enable_ec2_test_instance" {
  description = "Create an optional, small EC2 test instance in dev only."
  type        = bool
  default     = false

  validation {
    condition     = !(var.environment == "prod" && var.enable_ec2_test_instance)
    error_message = "EC2 test instances must never be enabled in prod."
  }

  validation {
    condition     = !var.enable_ec2_test_instance || var.environment == "dev"
    error_message = "EC2 test instances may only be enabled in dev."
  }

  validation {
    condition     = !var.enable_ec2_test_instance || var.enable_iam_role
    error_message = "The IAM role must be enabled when the optional EC2 instance is enabled."
  }
}

variable "ec2_free_tier_approved" {
  description = "Explicit confirmation that the selected account and instance type are approved for free-tier testing."
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_ec2_test_instance || var.ec2_free_tier_approved
    error_message = "Set ec2_free_tier_approved only after confirming the instance is eligible in your AWS account."
  }
}

variable "ec2_instance_type" {
  description = "Instance type for the optional dev test instance."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]+\\.[a-z0-9]+$", var.ec2_instance_type))
    error_message = "EC2 instance type must use the AWS family.size format."
  }
}
