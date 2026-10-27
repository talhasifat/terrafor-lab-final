# Cost notes

The default configuration creates no EC2 instance and no paid network or
database compute. It excludes NAT gateways, load balancers, RDS, EKS,
OpenSearch, and Elastic IPs.

The application bucket, on-demand DynamoDB table, IAM resources, standard-tier
SSM parameters, empty CloudWatch log groups, and security group are small
resources. S3 state storage and DynamoDB on-demand usage can still incur charges
if state, objects, table data, log data, or request volume grows. AWS pricing
and free-tier eligibility depend on the account and region, so no Terraform
configuration can guarantee a bill below $5.

Keep the test small: use dev only, do not enable EC2, do not upload objects or
write application logs, check the AWS Billing console, then destroy dev after
capturing the requested evidence. The separate remote-state bucket should be
kept; destroying it deletes the backend state.
