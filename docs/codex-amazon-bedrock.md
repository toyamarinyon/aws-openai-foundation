# Codex with Amazon Bedrock

## Goal

Use Codex from a local PC with Amazon Bedrock as the model provider, pinned to `ap-northeast-1`.
This is the primary Phase 1 sample path for Codex usage.

This path deliberately uses Codex's built-in `amazon-bedrock` provider instead of treating Bedrock Mantle as a custom OpenAI-compatible endpoint.
Terraform should provide IAM Identity Center access governance (users, group, permission set, and account assignment), while the local AWS SSO profile is configured manually.
That keeps authentication on the AWS SSO credential chain and avoids adding Tailscale, PrivateLink DNS forwarding, or Bedrock API key handling to the local Codex path.

## Codex configuration

Add this to your Codex `config.toml`:

```toml
model_provider = "amazon-bedrock"
model = "openai.gpt-oss-120b-1:0"

[model_providers.amazon-bedrock.aws]
profile = "codex-bedrock"
region = "ap-northeast-1"
```

The same snippet is available at `examples/codex-amazon-bedrock-config.toml`.

Terraform is responsible for the target account's IAM Identity Center access controls.
Use the following command once to create the local SSO profile that maps to the `codex_bedrock_access` permission set:

```bash
aws configure sso --profile codex-bedrock
```

When prompted, choose the `codex_bedrock_access` permission set in the target account and save credentials.
Keep `profile = "codex-bedrock"` in your local Codex configuration.

Terraform's `codex_bedrock_access` permission set uses a constrained inline policy that includes:

- `bedrock:GetFoundationModel`
- `bedrock:ListFoundationModels`
- `bedrock:InvokeModel`
- `bedrock:InvokeModelWithResponseStream`
- `bedrock-mantle:CreateInference`

Converse-style API calls are covered by `bedrock:InvokeModel` and `bedrock:InvokeModelWithResponseStream`; no separate `bedrock:Converse` permissions are required in the permission set.

The policy is intentionally scoped to `Resource = "*"` because Bedrock model ARNs can be highly variable across accounts and regions.

## Local prerequisites

- Codex is installed on the local PC.
- AWS CLI can complete `aws configure sso --profile codex-bedrock`.
- The `codex-bedrock` profile can call Amazon Bedrock in `ap-northeast-1`.
- The selected model is enabled or otherwise available in the target AWS account and region.

Quick credential check:

```bash
aws sts get-caller-identity --profile codex-bedrock
```

## Boundary

This Codex path starts from the local PC and reaches Amazon Bedrock through AWS's public service endpoint using AWS SSO credentials.
No VPC, PrivateLink, or Tailscale resources are managed by the deployable root for this path.

For Codex usage, the important closure properties are:

- use an AWS Bedrock provider rather than the OpenAI public API provider
- configure the Bedrock region as `ap-northeast-1`
- use an in-region model such as `openai.gpt-oss-120b-1:0`
- rely on AWS IAM / Identity Center credentials for local developer access; Terraform only manages the permission set and group membership, while `aws configure sso --profile codex-bedrock` is still a local manual step

## Validation

After updating Codex config, start Codex and run a small request in this repository.
If it fails, first confirm AWS credentials and Bedrock model availability before investigating Terraform networking.
