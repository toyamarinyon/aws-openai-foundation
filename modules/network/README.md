# `network` module

## Purpose

`network` provides a private-first VPC foundation for this repository.
It is intended to be composed by a thin root module and is intentionally not a general-purpose VPC module.
It keeps baseline networking explicit for the current Bedrock private connectivity use-case:

- private subnets as the default workload placement
- no public internet path
- private connectivity readiness for Amazon Bedrock

## What it creates

This module creates:

- one VPC (`enable_dns_support = true`, `enable_dns_hostnames = true`)
- one private subnet per auto-selected availability zone (first 3 available AZs in the region)
- one private route table per private subnet and explicit associations
- one security group for interface VPC endpoints
- fixed interface VPC endpoints: `bedrock`, `bedrock-runtime`

This module intentionally does not create:

- Internet Gateway
- NAT Gateway
- public subnets
- public route tables

## Example usage

```hcl
module "network" {
  source = "./modules/network"

  name_prefix            = "foundation"
  region                 = "ap-northeast-1"
  vpc_cidr               = "10.20.0.0/16"

  tags = {
    ManagedBy = "Terraform"
  }
}
```

## Assumptions and limitations

- The module assumes a private-first posture with minimized egress.
- Availability zones are not caller-configurable; the module uses `state = "available"` AZs and selects the first 3.
- Workloads that require internet package retrieval need an explicit egress pattern managed outside this baseline (for example dedicated egress VPC, artifact mirror, or controlled proxy path).
- Interface endpoint costs scale by AZ count; endpoint set is fixed to the minimum Bedrock-ready pair in this module.
- Private subnet slicing is fixed to `/16` -> `newbits=4` behavior. `vpc_cidr` must be large enough to derive 3 private subnets.
- Tags are caller-extensible, but this repository's root module intentionally passes only `ManagedBy = Terraform` by default to keep the baseline minimal.
