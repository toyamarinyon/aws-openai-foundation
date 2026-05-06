# aws-openai-foundation

This repository uses a single thin Terraform root module at the repository root.

Current deployable scope:
- IAM Identity Center baseline for one target AWS account via `modules/identity_center`
- Network foundation modules (`modules/network`, `modules/bedrock_connectivity`) are not used by the default deployable root.
- Primary Codex sample path uses Codex's built-in `amazon-bedrock` model provider from a local PC.
- Initial IAM Identity Center users are assigned to two groups:
  - `aws_administrators` with `administrator_access` (managed `AdministratorAccess`)
  - `codex_bedrock_users` with `codex_bedrock_access` (narrow Bedrock API permissions)
- The root module discovers the active IAM Identity Center instance automatically via the AWS provider
- Modules under `modules/developer_access` and `modules/bedrock_connectivity` remain available for separate connectivity workstreams but are intentionally excluded from this root.

Repository purpose:
- provide IAM Identity Center governance for local Codex access using the built-in `amazon-bedrock` provider.

## Structure

- Root module files: `main.tf`, `providers.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `backend.tf`
- Example local config files: `backend.hcl.example`, `terraform.tfvars.example`
- Reusable modules: `modules/`
- Guidance: `docs/terraform.md`

## Network and private connectivity modules

The following modules exist for future or separate stacks:

- `modules/network`
- `modules/bedrock_connectivity`
- `modules/developer_access`

They are not part of the root deployment and are intentionally not represented in default outputs.

## Local Codex sample path (ULT-13)

The preferred local-PC path is Codex's built-in `amazon-bedrock` model provider:

```toml
model_provider = "amazon-bedrock"
model = "openai.gpt-oss-120b-1:0"

[model_providers.amazon-bedrock.aws]
profile = "codex-bedrock"
region = "ap-northeast-1"
```

See `docs/codex-amazon-bedrock.md` and `examples/codex-amazon-bedrock-config.toml`.

This uses AWS credentials on the local PC and does not require Tailscale, split DNS, or PrivateLink from the local PC into the VPC.

## Before you run Terraform

Terraform in this repository assumes a few prerequisites already exist.

Minimum manual setup:

- AWS account creation and root-account hardening
- AWS Organizations and IAM Identity Center enablement
- backend bucket creation with AWS CLI
- Terraform execution access

Recommended sequence:

1. Create or prepare the AWS account.
   Use an AWS Organizations management account if you want the recommended IAM Identity Center organization-instance model.
2. Harden the root account.
   Enable root MFA, confirm recovery access, and avoid root access keys.
3. Configure account contacts.
   Set the primary contact plus billing, operations, and security alternate contacts.
4. Enable AWS Organizations if needed.
5. Enable IAM Identity Center from the AWS Management Console as an organization instance.
   Terraform assumes the IAM Identity Center instance already exists and discovers it automatically with the AWS provider.
   At the same time, open `Settings > Authentication > Standard authentication` and enable `Send email OTP` for users created through API, CLI, or Terraform. This makes first-time sign-in smoother for users created by this repository.
6. Prepare the Terraform backend bucket.

Example AWS CLI flow for backend setup:

```bash
aws login --profile bootstrap --region ap-northeast-1
aws sts get-caller-identity --profile bootstrap

export AWS_REGION=ap-northeast-1
export STATE_BUCKET_NAME=replace-with-globally-unique-bucket-name

aws s3api create-bucket \
  --bucket "$STATE_BUCKET_NAME" \
  --region "$AWS_REGION" \
  --create-bucket-configuration LocationConstraint="$AWS_REGION" \
  --profile bootstrap

aws s3api put-bucket-versioning \
  --bucket "$STATE_BUCKET_NAME" \
  --versioning-configuration Status=Enabled \
  --profile bootstrap

aws s3api put-public-access-block \
  --bucket "$STATE_BUCKET_NAME" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true \
  --profile bootstrap

cp backend.hcl.example backend.hcl
perl -0pi -e 's/replace-with-terraform-state-bucket/$ENV{STATE_BUCKET_NAME}/g' backend.hcl
```

Notes:

- This repository uses `key = "terraform/terraform.tfstate"` by default, so only the backend bucket name needs to be set in `backend.hcl`.
- If you use `us-east-1`, adjust the S3 bucket-creation command for that region's special behavior.

## Usage

1. Create `backend.hcl` from `backend.hcl.example` and set the real S3 backend bucket name.
2. Create `terraform.tfvars` from `terraform.tfvars.example` and update it for your environment.

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. Review and update `terraform.tfvars` (for example `target_account_id` and `users`).

   You can fetch the current AWS account ID with:

   ```bash
   aws sts get-caller-identity --query Account --output text
   ```

   If you are using a named AWS CLI profile:

   ```bash
   aws sts get-caller-identity --profile bootstrap --query Account --output text
   ```

4. Run:
   - `terraform init -backend-config=backend.hcl`
   - `terraform plan`
   - `terraform apply`

Backend bootstrap can be handled outside Terraform (for example with AWS CLI), consistent with `docs/terraform.md`.
