# Architecture

This is a Terraform-managed set of independent AWS services, not a deployed
three-tier application. No application code, compute, database server, load
balancer, NAT gateway, or public ingress is created by default.

```text
Terraform root (dev / staging / prod tfvars)
  |
  +-- S3 application bucket
  |     +-- private access, encryption, versioning by environment
  |     +-- optional object-expiration lifecycle rule
  |
  +-- DynamoDB on-demand configuration table (optional by environment)
  +-- IAM EC2 role and scoped S3/SSM policy (optional by environment)
  +-- SSM Standard String parameters (for_each)
  +-- CloudWatch log groups with short retention (for_each)
  +-- Security group in the existing default VPC
  |     +-- no inbound rules unless CIDRs are explicitly configured
  +-- Optional EC2 test instance (disabled; dev and approval only)

Terraform state --> encrypted, versioned S3 backend bucket
```

The backend bucket is a prerequisite and is kept separate from the application
bucket. S3 bucket names are globally unique, so select an available name using
the same company, project, learner ID, and region-short naming components.
