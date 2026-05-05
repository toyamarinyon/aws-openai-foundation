# ULT-21 developer access implementation runbook

## Scope

This issue implements the dedicated AWS-side developer path introduced in ULT-20:
- dedicated public developer-access subnet and route table
- Tailscale subnet-router EC2 instance (no inbound SG rules), created when instance provisioning is enabled
- IAM instance profile and SSM access
- Tailscale OAuth secret from AWS Secrets Manager at boot
- EventBridge Scheduler auto-stop

The Bedrock connectivity module remains unchanged.

## Prerequisites

- Tailscale OAuth client created in the target Tailscale tailnet
- Secret in AWS Secrets Manager containing the Tailscale OAuth client secret string
- Secrets Manager ARN stored in `developer_access_tailscale_oauth_client_secret_arn`
- AWS credentials with rights to run Terraform and manage the resources in this stack
- For all other developer-access routing and scheduler behavior, either update `modules/developer_access` defaults or pass overrides through root module wiring in `main.tf`.

## Bootstrap and verification

1. Deploy Terraform.
   By default, the repository root wires `enable_router_instance = false`, so foundational resources are created without launching the router instance.

   To launch the router instance in a follow-up apply, update root wiring to set `enable_router_instance = true`, then re-apply after:
   - approving the router in the Tailscale admin console
   - confirming the subnet CIDRs to advertise are correct
2. Verify the router instance and subnet outputs:

```bash
terraform output developer_access_router_instance_id
terraform output developer_access_router_public_ip
terraform output developer_access_subnet_id
terraform output developer_access_advertised_private_subnet_cidrs
```
When the router is disabled, `developer_access_router_instance_id` and `developer_access_router_public_ip` return `null`.

3. Check SSM reachability:

```bash
aws ssm start-session \
  --target $(terraform output -raw developer_access_router_instance_id)
```

4. On the instance, verify tailscaled is running:

```bash
sudo tailscale status
```

## Start / stop runbook

Manual start (when router instance was enabled):

```bash
aws ec2 start-instances \
  --instance-ids $(terraform output -raw developer_access_router_instance_id)
```

Manual stop:

```bash
aws ec2 stop-instances \
  --instance-ids $(terraform output -raw developer_access_router_instance_id)
```

To stop/start from console, use EC2 instance controls and confirm the scheduler does not conflict with manual operations.

The router preserves its identity across stop/start through the same EC2 instance and persistent root volume.

## EventBridge stop schedule

- Default schedule: `cron(0 3 * * ? *)`
- Timezone: `Asia/Tokyo`
- Behavior: daily auto-stop via `ec2:StopInstances`
- The stop schedule is created only when the router instance is enabled and auto-stop is enabled.
- To disable it, edit the module wiring in `main.tf` and pass `auto_stop_schedule_enabled = false` to `module.developer_access`, or change the module default in `modules/developer_access`.
- If the router is disabled, no schedule is created.

## Tailscale admin console approval steps

1. In the Tailscale admin console, confirm the subnet router device is enrolled.
2. In **Machines**, locate the hostname configured by the module's `tailscale_hostname` input.
3. Approve the device and advertised routes.
4. Confirm route list includes only the private subnet CIDRs from `module.network.private_subnet_cidrs`.
5. Confirm **Exit node** is not enabled and SSH passthrough is disabled.

Do not use `preauthorized=true`.

Notes:

- This implementation uses default Tailscale subnet-router SNAT behavior by passing `--snat-subnet-routes=true`.
- Private subnet route tables are not updated with return routes; the router relies on Tailscale routing and optional SNAT rather than private subnet route-table advertisement.

## Route advertisement behavior

`tailscale up` is run with:

- `--advertise-routes=<private subnet CIDRs from module.network.private_subnet_cidrs>`
- `--accept-dns=false`
- `--ssh=false`
- `--advertise-tags=<module developer_access input tailscale_advertise_tags>`
- `--hostname=<module developer_access input tailscale_hostname>`
- `--reset`
- `--snat-subnet-routes=true`

Avoid advertising the full VPC CIDR by design.

## Troubleshooting

- If routes fail to appear, ensure the instance is connected and approved in the Tailscale admin console.
- If bootstrap fails, check user-data logs:

```bash
sudo journalctl -u tailscaled -u amazon-ssm-agent
```

- Confirm AWS profile policy allows `secretsmanager:GetSecretValue` for only the specified OAuth secret ARN.
