# Codex with Amazon Bedrock

## Goal

Use Codex from a local PC with Amazon Bedrock as the model provider, pinned to `ap-northeast-1`.
This is the primary Phase 1 sample path for Codex usage.

This path deliberately uses Codex's built-in `amazon-bedrock` provider instead of treating Bedrock Mantle as a custom OpenAI-compatible endpoint.
That keeps authentication on the normal AWS credential chain and avoids adding Tailscale, PrivateLink DNS forwarding, or Bedrock API key handling to the local Codex path.

## Codex configuration

Add this to your Codex `config.toml`:

```toml
model_provider = "amazon-bedrock"
model = "openai.gpt-oss-120b"

[model_providers.amazon-bedrock.aws]
profile = "default"
region = "ap-northeast-1"
```

The same snippet is available at `examples/codex-amazon-bedrock-config.toml`.

## Local prerequisites

- Codex is installed on the local PC.
- AWS CLI credentials are available through the configured profile.
- The AWS profile can call Amazon Bedrock in `ap-northeast-1`.
- The selected model is enabled or otherwise available in the target AWS account and region.

Quick credential check:

```bash
aws sts get-caller-identity --profile default
```

## Boundary

This Codex path starts from the local PC and reaches Amazon Bedrock through AWS's public service endpoint using AWS credentials.
It does not prove local-PC-to-VPC PrivateLink connectivity.

The Phase 1 private-network foundation remains useful for AWS-internal workloads:

- `modules/network` creates the private VPC foundation.
- `modules/bedrock_connectivity` creates the `bedrock-mantle` PrivateLink path.
- `modules/developer_access` is optional developer access infrastructure, not the primary Codex path.

For Codex usage, the important closure properties are:

- use an AWS Bedrock provider rather than the OpenAI public API provider
- configure the Bedrock region as `ap-northeast-1`
- use an in-region model such as `openai.gpt-oss-120b`
- rely on AWS IAM / Identity Center credentials for local developer access

## Validation

After updating Codex config, start Codex and run a small request in this repository.
If it fails, first confirm AWS credentials and Bedrock model availability before investigating Terraform networking.
