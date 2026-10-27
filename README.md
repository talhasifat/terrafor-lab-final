# Terraform AWS Assignment

## Project purpose

This project demonstrates a single, reusable, flat Terraform root for managing
small AWS resources in dev, staging, and prod. Each AWS service is provisioned
and configured by Terraform. It is not a three-tier application and does not
deploy application code.

## Architecture overview

The root configuration manages an application S3 bucket, an optional
PAY_PER_REQUEST DynamoDB table, a least-privilege IAM role and policy, standard
SSM String parameters, short-retention CloudWatch log groups, and a security
group. A small EC2 test instance is optional and disabled in every supplied
environment file.

See [docs/architecture.md](./docs/architecture.md) for the resource diagram.

## Folder structure

```text
terraform-assignment/
├── backend.tf
├── cloudwatch.tf
├── data.tf
├── dynamodb.tf
├── ec2-optional.tf
├── iam.tf
├── locals.tf
├── outputs.tf
├── providers.tf
├── s3.tf
├── security-group.tf
├── ssm.tf
├── variables.tf
├── versions.tf
├── envs/
│   ├── dev.tfvars
│   ├── staging.tfvars
│   └── prod.tfvars
├── docs/
│   ├── architecture.md
│   └── cost-notes.md
└── evidence/
```

There are no Terraform modules. The root files separate resources by AWS
service.

## AWS services used

- S3: private application bucket and remote Terraform state backend.
- DynamoDB: small on-demand configuration table.
- IAM: EC2 trust role and a generated policy limited to the application bucket
  and this project's SSM parameter path.
- SSM Parameter Store: Standard-tier String parameters only.
- CloudWatch: log groups with environment-specific retention.
- EC2 security groups: an existing default VPC is used; HTTPS ingress is empty
  unless CIDRs are explicitly configured.
- EC2: optional dev-only test instance, disabled by default.

## Naming

All Terraform resource names are assembled in `locals.tf` from the company,
project, environment short name, learner ID, resource type, and region short
name:

```text
<company>-<project>-<env-short>-<learner-id>-<resource>-<region-short>
```

For example, the dev application bucket is named using the `dev` and `use1`
short names with `ld30260` between them. Change naming inputs in the
environment tfvars files; resource names are not hardcoded per environment in
the resource files.

## Cost estimate and cost safety rules

The default configuration has no running compute and creates no NAT gateway,
load balancer, managed database, or other excluded service. See
[docs/cost-notes.md](./docs/cost-notes.md). AWS charges depend on account,
region, usage, and free-tier eligibility; verify the AWS Billing console and
keep the exercise below the assignment's $5 limit.

- Apply dev only.
- Keep `enable_ec2_test_instance = false`.
- Do not upload objects or generate application logs during the exercise.
- Plan staging and prod only; do not apply them.
- Save evidence, destroy dev, and retain the separate state bucket.

## Prerequisites

- Terraform 1.10 or later.
- AWS CLI configured with credentials for the target account.
- AWS permissions to create and manage the listed resources and to create,
  encrypt, version, and block public access on the separate state bucket.
- A default VPC in the selected region for the required security group.

No AWS resources were created while preparing this project. The state bucket
must exist before `terraform init`; an S3 backend cannot create its own bucket.
Use a globally unique bucket name, keep it separate from the application
bucket, and run these PowerShell commands once:

```powershell
$env:AWS_REGION = "us-east-1"
$env:TF_STATE_BUCKET = "<globally-unique-state-bucket-name>"

if ($env:AWS_REGION -eq "us-east-1") {
  aws s3api create-bucket --bucket $env:TF_STATE_BUCKET --region $env:AWS_REGION
} else {
  aws s3api create-bucket --bucket $env:TF_STATE_BUCKET --region $env:AWS_REGION --create-bucket-configuration LocationConstraint=$env:AWS_REGION
}

aws s3api put-public-access-block --bucket $env:TF_STATE_BUCKET --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
aws s3api put-bucket-encryption --bucket $env:TF_STATE_BUCKET --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-bucket-versioning --bucket $env:TF_STATE_BUCKET --versioning-configuration Status=Enabled
```

Choose a bucket name using the project naming components and add a suffix if
the name is already taken. Do not store AWS credentials in this repository.
Set the backend key once; Terraform workspaces keep each environment's state
separate:

```powershell
$env:TF_STATE_KEY = "terraform.tfstate"
terraform init `
  -backend-config="bucket=$env:TF_STATE_BUCKET" `
  -backend-config="key=$env:TF_STATE_KEY" `
  -backend-config="region=$env:AWS_REGION" `
  -backend-config="encrypt=true" `
  -backend-config="use_lockfile=true"
```

## How to run dev

Run from the project root after the state bucket is ready and `terraform init`
has completed:

```powershell
terraform fmt -recursive
terraform validate
terraform workspace new dev
terraform plan -var-file=envs/dev.tfvars -out=dev.tfplan
terraform apply dev.tfplan
terraform output
```

Save the real command output under `evidence/`. The fmt and validate files
contain the local checks already run; the plan, apply, output, and destroy
files are placeholders to replace with your actual AWS-run output. Do not
commit `dev.tfplan`, `.terraform/`, or any state file.

## How to plan staging and prod

Create a separate workspace for each environment and plan without applying:

```powershell
terraform workspace new staging
terraform plan -var-file=envs/staging.tfvars

terraform workspace new prod
terraform plan -var-file=envs/prod.tfvars
```

Prod requires stricter tags, S3 versioning, and `prevent_destroy = true`.
Terraform lifecycle `prevent_destroy` is a literal-only setting and cannot be
conditionally driven by a variable; this configuration enforces the requested
production flag and enables DynamoDB's native deletion protection. Keep prod
plan-only as required. Never apply the prod plan for this assignment.

## How to destroy dev resources

Return to the dev workspace, destroy its resources, and capture the actual
output:

```powershell
terraform workspace select dev
terraform destroy -var-file=envs/dev.tfvars
```

Keep the remote state bucket so the state remains available. Do not destroy
the backend bucket as part of the dev cleanup.

## Terraform features demonstrated

- Three environment tfvars files drive one shared root configuration.
- Locals map full environment and region names to short naming components.
- Conditional expressions control versioning, optional resources, and
  environment-aware tags.
- `count` gates DynamoDB, IAM, and optional EC2 resources.
- `for_each` creates multiple SSM parameters and log groups.
- A dynamic block creates the optional S3 lifecycle rule and IAM statements.
- Variable validation checks environment, names, flags, CIDRs, and retention.
- Outputs safely return `null` or empty maps for disabled resources.

## Known limitations

- The security group uses the account's default VPC; the selected region must
  have one.
- S3 bucket names are globally unique. If the generated application bucket
  name is taken, change the project value in all three tfvars files.
- The state bucket is intentionally created before Terraform initialization;
  Terraform cannot bootstrap the bucket that stores its own state.
- The optional EC2 instance may incur charges despite its small size. It
  requires explicit free-tier approval and is disabled by default.
- AWS usage costs are account- and region-specific; monitor actual spend.
