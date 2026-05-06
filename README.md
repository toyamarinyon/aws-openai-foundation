# aws-openai-foundation

This repository uses a single thin Terraform root module at the repository root.

Current deployable scope:
- IAM Identity Center baseline for one target AWS account via `modules/identity_center`
- Private-first VPC foundation in `ap-northeast-1` via `modules/network`
- Private endpoint foundation for the OpenAI-compatible Bedrock Responses API path via `modules/bedrock_connectivity`
- Primary Codex sample path uses Codex's built-in `amazon-bedrock` model provider from a local PC.
- Initial human IAM Identity Center user and membership in `aws_administrators`
- The root module discovers the active IAM Identity Center instance automatically via the AWS provider
- Dedicated developer access foundation is composed in `modules/developer_access` with a public subnet, route-table, IGW, and networking/IAM scaffolding.
- The developer-access EC2 router is not started by default in this root deployment; enabling that action is done by wiring `enable_router_instance = true` in the module call.
- PrivateLink remains part of the AWS-internal foundation; it is not required for the default local Codex path.

Repository purpose:
- provide a closed-network endpoint path for Codex to reach an OpenAI-compatible (Responses API-compatible) API on AWS

## Structure

- Root module files: `main.tf`, `providers.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `backend.tf`
- Example local config files: `backend.hcl.example`, `terraform.tfvars.example`
- Reusable modules: `modules/`
- Guidance: `docs/terraform.md`

## Network foundation decisions (ULT-10)

- Private-first layout: VPC with private subnets only; no public subnets.
- Internet exposure: no Internet Gateway and no NAT Gateway.
- Egress posture: outbound internet egress is intentionally blocked by default.
- Private service access: Bedrock-related interface VPC endpoints are modeled in a dedicated connectivity module.
- Explicit endpoint set: baseline creates only `bedrock-mantle` (OpenAI-compatible Bedrock API path).
- Fixed subnet slicing: private subnets are fixed to `/16` -> `newbits=4` behavior for this foundation.
- AZ selection is automatic: the module selects the first 3 `state = "available"` AZs in the configured region.
- Baseline controls: interface endpoint traffic is restricted by a dedicated security group (HTTPS from VPC CIDR only), private DNS is enabled by default, and custom endpoint policies are optional.

Tradeoffs and assumptions:
- Workloads that need internet package retrieval should use explicit controlled patterns (for example dedicated egress VPC, artifact mirror, or temporary/proxied egress path).
- This baseline is optimized for minimizing public exposure and unnecessary egress, not for internet-dependent bootstrap flows.
- This is not a general-purpose VPC module set; it is a focused private foundation for Codex access to the OpenAI-compatible Bedrock API path.
- Additional Bedrock endpoints (`bedrock`, `bedrock-runtime`, `bedrock-agent`, `bedrock-agent-runtime`) are intentionally not created by default and should be added only when needed.
- Supporting AWS services beyond Bedrock itself are intentionally not auto-created. If a workload later needs additional private AWS APIs, those should be added explicitly and reviewed as separate connectivity concerns.
- Scope boundary: this repository and ULT-11 cover AWS-side private endpoint provisioning (`bedrock-mantle` PrivateLink path in VPC). End-to-end reachability from local PCs to that private path is out of scope here and should be handled by separate connectivity issues.
- Developer access decision: ULT-20 selects a dedicated public-subnet Tailscale subnet router with no inbound access as the preferred local-PC access path into the private network. See `docs/ult-20-developer-access.md`; implementation should stay separate from `modules/bedrock_connectivity`.
- ULT-21 implements this path with `modules/developer_access`, including route-table isolation, Tailscale bootstrap, and auto-stop scheduling.
- In the current supported root wiring, ULT-21 deploys foundational resources only. The router instance and any schedule targeting it are disabled until `enable_router_instance` is explicitly set true in the module wiring and Tailscale admin approval has been completed.
- Root tag strategy is intentionally minimal and only sets `ManagedBy = Terraform` by default. The module-level `tags` input still leaves room for callers to extend tags later if needed.

## Local Codex sample path (ULT-13)

The preferred local-PC path is Codex's built-in `amazon-bedrock` model provider:

```toml
model_provider = "amazon-bedrock"
model = "openai.gpt-oss-120b"

[model_providers.amazon-bedrock.aws]
profile = "default"
region = "ap-northeast-1"
```

See `docs/codex-amazon-bedrock.md` and `examples/codex-amazon-bedrock-config.toml`.

This uses AWS credentials on the local PC and does not require Tailscale, split DNS, or PrivateLink from the local PC into the VPC. The private VPC and `bedrock-mantle` PrivateLink path remain the AWS-internal foundation for workloads that run inside AWS.

## Developer access runbook

- See `docs/ult-21-developer-access.md` for startup/shutdown commands, admin approval steps, and route-verification guidance.

## Before you run Terraform

Terraform in this repository assumes a few prerequisites already exist.

Minimum manual setup:

- AWS account creation and root-account hardening
- AWS Organizations and IAM Identity Center enablement
- Tailscale tag and OAuth client for the subnet router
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
6. Prepare Tailscale credentials for the developer access subnet router.
7. Prepare the Terraform backend bucket.

### Tailscale subnet-router credential setup

The developer access module registers the EC2 subnet router with Tailscale during instance bootstrap.
It reads a Tailscale OAuth client secret from AWS Secrets Manager at boot time, so the secret value is not passed through Terraform variables or stored in Terraform state.

In Tailscale:

1. Open the Tailscale admin console.
2. Ensure the tailnet policy defines the subnet-router tag used by this repository.
   The module default is `tag:subnet-router`.
3. Open the Trust credentials page.
4. Create a new OAuth credential.
5. Grant the OAuth client the `auth_keys` scope and allow the subnet-router tag, for example `tag:subnet-router`.
6. Generate the credential and copy the OAuth client secret immediately.
   Tailscale only shows the secret when the credential is created.

Store the OAuth client secret in AWS Secrets Manager:

```bash
export AWS_REGION=ap-northeast-1
export TAILSCALE_OAUTH_CLIENT_SECRET=replace-with-oauth-client-secret

aws secretsmanager create-secret \
  --name tailscale/dev/oauth-client-secret \
  --secret-string "$TAILSCALE_OAUTH_CLIENT_SECRET"
```

Then use the returned secret ARN as `developer_access_tailscale_oauth_client_secret_arn` in `terraform.tfvars`.

Notes:

- Do not store the OAuth client secret itself in `terraform.tfvars`.
- Do not add `preauthorized=true` to the OAuth secret for the initial setup. Approve the device and advertised routes manually in the Tailscale admin console after `terraform apply`.
- The OAuth client must be allowed to use the same tag that the router advertises. With the module defaults, that tag is `tag:subnet-router`.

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

3. Review and update `terraform.tfvars` (for example `target_account_id`, network CIDR, and `users`).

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
