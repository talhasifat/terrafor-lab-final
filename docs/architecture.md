# Architecture

This diagram shows the dev resources created by Terraform from
`envs/dev.tfvars`. It represents independent AWS services managed through
Terraform, not a deployed three-tier application. No application code, compute
instance, database server, load balancer, or NAT gateway is deployed.

```mermaid
flowchart LR
    terraform["Terraform root<br/>envs/dev.tfvars"]

    subgraph aws["AWS account - us-east-1"]
        subgraph dev["Dev resources - ld30260"]
            bucket["S3 application bucket<br/>bjit-tfassign-dev-ld30260-app-bucket-use1<br/>Private; AES256; versioning suspended<br/>Object expiration after 7 days"]
            table["DynamoDB table<br/>bjit-tfassign-dev-ld30260-config-table-use1<br/>PAY_PER_REQUEST"]
            role["IAM role<br/>bjit-tfassign-dev-ld30260-app-role-use1"]
            policy["Inline IAM policy<br/>Scoped S3 access and SSM parameter reads"]
            parameters["SSM Parameter Store<br/>3 Standard String parameters"]
            logs["CloudWatch Logs<br/>app and worker log groups<br/>7-day retention"]
            vpc["Default VPC"]
            sg["Security group<br/>No inbound rules"]
            ec2["EC2 test instance<br/>Disabled"]
        end

        state["Separate Terraform state bucket<br/>bjit-tfassign-global-ld30260-tfstate-use1-20261027<br/>Versioned; encrypted; public access blocked"]
    end

    terraform --> bucket
    terraform --> table
    terraform --> role
    terraform --> policy
    terraform --> parameters
    terraform --> logs
    terraform --> sg
    terraform --> state
    role --> policy
    sg --> vpc
```

The state bucket is bootstrapped separately and persists after dev resources
are destroyed. The application bucket is a different Terraform-managed
resource. SSM parameter names and log-group names are generated from the same
environment, learner, and region naming inputs.

| Dev resource | Generated name or configuration |
|---|---|
| Application S3 bucket | `bjit-tfassign-dev-ld30260-app-bucket-use1` |
| DynamoDB table | `bjit-tfassign-dev-ld30260-config-table-use1` |
| IAM role | `bjit-tfassign-dev-ld30260-app-role-use1` |
| SSM parameters | Three Standard String parameters under `/bjit-tfassign-dev-ld30260-app-use1/` |
| CloudWatch log groups | `/bjit-tfassign-dev-ld30260-app-logs-use1/app` and `/worker` |
| Security group | Created in the existing default VPC, with no ingress rules |
| EC2 instance | Not created; disabled in `envs/dev.tfvars` |

Staging and prod use the same Terraform root with their own tfvars files; they
are plan-only for this assignment.
