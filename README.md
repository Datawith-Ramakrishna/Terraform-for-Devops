# Terraform AWS Infrastructure (IaC)

Modular, multi-environment AWS infrastructure provisioned with Terraform. A single reusable module deploys EC2, S3, and DynamoDB consistently across dev, staging, and production — with security hardening built in and a remote backend for safe, shared state management.

---

## Architecture

```
                        ┌─────────────────────────────┐
                        │   modules/my_app_infra_module│
                        │                              │
                        │  ┌────────┐ ┌──────┐ ┌─────┐ │
                        │  │  EC2   │ │  S3  │ │Dynamo│ │
                        │  │instance│ │bucket│ │ DB   │ │
                        │  └────────┘ └──────┘ └─────┘ │
                        │  + IAM role (least privilege)│
                        └───────────┬──────────────────┘
                                    │ called by
              ┌─────────────────────┼─────────────────────┐
              ▼                     ▼                      ▼
    environments/dev      environments/staging   environments/production
    (visqua-dev-*)         (visqua-staging-*)      (visqua-production-*)

    Each environment's state stored remotely in:
    S3 bucket:      visqua-terraform-state-rk2026
    Lock table:      visqua-terraform-locks (DynamoDB)
```

One module, called three times with different input variables, producing three fully independent, correctly-named, non-colliding sets of infrastructure.

---

## What this demonstrates

- **Infrastructure as Code** — every resource is defined in version-controlled `.tf` files, not clicked together manually in the AWS Console
- **Modularity (DRY)** — EC2 + S3 + DynamoDB + IAM are defined once in `modules/my_app_infra_module`, reused across all three environments
- **Multi-environment consistency** — dev, staging, and production are guaranteed to be structurally identical, since they're built from the same module with different inputs
- **Least-privilege IAM** — each environment's EC2 instance can only access *its own* S3 bucket and DynamoDB table, scoped by resource ARN rather than wildcard permissions
- **Security hardening by default** — S3 versioning, S3 server-side encryption, S3 public-access blocking, and DynamoDB point-in-time recovery are baked into the module, so every environment gets them automatically
- **Remote state with locking** — Terraform state is stored in S3 (versioned, encrypted) instead of a local file, with a DynamoDB table preventing two concurrent `apply` runs from corrupting shared state

---

## Repository structure

```
.
├── bootstrap/                      # One-time setup: creates the S3 bucket + DynamoDB
│   └── main.tf                     # table used to store all environments' remote state
│
├── modules/
│   └── my_app_infra_module/
│       ├── main.tf                 # EC2, S3 (+ hardening), DynamoDB, IAM role/policy
│       ├── variables.tf
│       └── outputs.tf
│
└── environments/
    ├── dev/
    │   ├── main.tf                 # Calls the module with environment = "dev"
    │   └── outputs.tf
    ├── staging/
    │   ├── main.tf                 # environment = "staging"
    │   └── outputs.tf
    └── production/
        ├── main.tf                 # environment = "production"
        └── outputs.tf
```

---

## How it works

1. **`bootstrap/`** is applied once, manually, using local state. It creates the S3 bucket and DynamoDB table that every other environment will use to store *their* state remotely — solving the chicken-and-egg problem of "what stores the state for the thing that stores state."

2. **`modules/my_app_infra_module/`** defines the actual infrastructure — EC2 instance, S3 bucket with versioning/encryption/public-access-block, DynamoDB table with point-in-time recovery, and an IAM role/policy/instance-profile scoped to only that environment's own resources.

3. **`environments/<env>/`** calls the module with environment-specific values (`environment = "dev"`, a unique `bucket_suffix`, etc.) and configures a remote backend pointing at the bootstrap bucket/table, with a unique `key` per environment so state files don't collide:

```hcl
backend "s3" {
  bucket         = "visqua-terraform-state-rk2026"
  key            = "dev/terraform.tfstate"   # staging/production use their own key
  region         = "eu-central-1"
  dynamodb_table = "visqua-terraform-locks"
  encrypt        = true
}
```

---

## Setup & usage

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [AWS CLI](https://aws.amazon.com/cli/) configured (`aws configure`) with an IAM user that has programmatic access
- An AWS account (this project uses free-tier-eligible resources, but review costs before applying)

### 1. Bootstrap the remote state backend (one time only)

```bash
cd bootstrap
terraform init
terraform apply
```

### 2. Deploy an environment

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

Repeat for `staging` and `production`.

### 3. Tear down

```bash
cd environments/dev
terraform destroy
```

> The `bootstrap/` state bucket has `prevent_destroy = true` set, so it survives even if `terraform destroy` is accidentally run there — protecting the shared state for all environments.

---

## Security notes

- IAM policies grant access by specific resource ARN, not `Resource = "*"` — a compromised instance in one environment cannot reach another environment's data
- S3 buckets block all public access by default (`aws_s3_bucket_public_access_block`)
- State files are encrypted at rest in S3 and versioned, so a corrupted or accidentally-modified state file can be rolled back
- No secrets are hardcoded in this repo; `terraform.tfvars` (which would contain any account-specific values) is gitignored

---

## Possible extensions

- Move from a single EC2 instance to an Auto Scaling Group across multiple Availability Zones
- Replace the default VPC with a dedicated VPC + private subnets
- Store sensitive variables in AWS Secrets Manager or SSM Parameter Store instead of `.tfvars`
- Add a GitHub Actions workflow to run `terraform plan` automatically on pull requests
