# `bedrock_connectivity` module

## Purpose

`bedrock_connectivity` provides Bedrock-specific private connectivity for this repository.
It keeps the root module thin by owning the service-facing interface endpoints, their security group, and private DNS behavior separately from the base VPC primitives.
The default scope is a mantle-only endpoint path for OpenAI-compatible Responses API traffic.

## What it creates

This module creates:

- one security group for Bedrock-related interface VPC endpoints
- interface VPC endpoints for the selected Bedrock service set
- optional explicit endpoint policies attached to each interface endpoint

Default endpoint set:

- `bedrock-mantle`

Optional (opt-in) endpoints:

- `bedrock`
- `bedrock-runtime`
- `bedrock-agent`
- `bedrock-agent-runtime`

## Example usage

```hcl
module "bedrock_connectivity" {
  source = "./modules/bedrock_connectivity"

  name_prefix        = "foundation"
  region             = "ap-northeast-1"
  vpc_id             = module.network.vpc_id
  vpc_cidr           = module.network.vpc_cidr
  private_subnet_ids = module.network.private_subnet_ids

  tags = {
    ManagedBy = "Terraform"
  }
}
```

## Assumptions and limitations

- The default service list is intentionally scoped to `bedrock-mantle` for the OpenAI-compatible Responses API path in closed-network environments.
- Additional Bedrock endpoints are opt-in and should be added only when a concrete workload needs them.
- By default this module does not set a custom endpoint policy (`endpoint_policy_json = null`) and uses AWS default endpoint policy behavior. If you need stricter endpoint-level constraints, pass an explicit `endpoint_policy_json` and review it with IAM policy controls.
- Supporting services outside Bedrock itself, such as package mirrors or other AWS APIs a workload might call, should be modeled separately so the closed-network story stays reviewable.
- Scope boundary: this module owns AWS-side PrivateLink resources inside the VPC (endpoint ENIs, SG attachment, private DNS behavior, endpoint policy wiring). Connectivity from developer laptops or other external clients to that private network path is out of scope for this module and should be handled in separate issues.
