output "environment" {
  description = "Environment selected by the active workspace and tfvars file."
  value       = var.environment
}

output "app_bucket_name" {
  description = "Name of the application S3 bucket."
  value       = aws_s3_bucket.app.id
}

output "dynamodb_table_name" {
  description = "Name of the optional DynamoDB table, or null when disabled."
  value       = var.enable_dynamodb ? aws_dynamodb_table.config[0].name : null
}

output "iam_role_arn" {
  description = "ARN of the optional application IAM role, or null when disabled."
  value       = var.enable_iam_role ? aws_iam_role.app[0].arn : null
}

output "ssm_parameter_names" {
  description = "Names of the created SSM parameters."
  value       = { for key, parameter in aws_ssm_parameter.app : key => parameter.name }
}

output "cloudwatch_log_group_names" {
  description = "Names of the created CloudWatch log groups."
  value       = { for key, group in aws_cloudwatch_log_group.app : key => group.name }
}

output "security_group_id" {
  description = "ID of the application security group."
  value       = aws_security_group.app.id
}

output "ec2_instance_id" {
  description = "ID of the optional EC2 instance, or null when disabled."
  value       = var.enable_ec2_test_instance ? aws_instance.optional[0].id : null
}
