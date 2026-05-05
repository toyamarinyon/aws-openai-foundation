# `developer_access` module

## Purpose

`developer_access` provides a dedicated Tailscale subnet-router path for developer access into the private network.
It keeps the developer entry point separate from `bedrock_connectivity`, and preserves the private subnet route-table posture by creating
its own public subnet and route table.

## What it creates

- one dedicated public subnet for the subnet-router EC2 instance
- one dedicated route table with an internet gateway default route
- one security group with no inbound rules
- one IAM role and instance profile with SSM access
- one least-privilege IAM policy for reading a single Secrets Manager secret
- one Tailscale-capable EC2 router with bootstrap user data (enabled by `enable_router_instance`)
- EventBridge Scheduler stop schedule (default 03:00 Asia/Tokyo), created only when router instance is enabled

## Interface notes

- `private_subnet_cidrs` should come from `module.network.private_subnet_cidrs` values.
- The Tailscale auth key is never passed into Terraform state; the module uses `aws secretsmanager get-secret-value`
  from user data.
- The schedule expression is evaluated with `schedule_expression_timezone`; if that input is unsupported, review the
  provider behavior in your environment.

## Assumptions and constraints

- The subnet router instance uses Amazon Linux 2023 ARM64 via `aws_ssm_parameter`.
- Tailscale `up` uses `--accept-dns=false`, `--ssh=false`, and does not use `preauthorized=true`.
- This module does not modify private subnet route tables. Return connectivity relies on Tailscale subnet-router behavior with default SNAT for advertised routes (`--snat-subnet-routes=true`).
- Outbound network rules are exact and intentionally scoped:
  - TCP 443 for Tailscale control plane traffic, AWS API calls (SSM), and package repository updates.
  - UDP 3478 for Tailscale STUN/relay control.
  - UDP 41641 for direct Tailscale WireGuard transport.
  - Direct path traffic uses UDP 41641; if upstream blocks direct UDP, connectivity falls back to DERP/relay on UDP 3478 and control traffic on TCP 443.
- The module can be applied in foundational mode only by setting `enable_router_instance = false`, which still creates subnet/network/IAM prerequisites but skips EC2 and scheduler resources that depend on the instance.
