# ULT-20 developer access path

## Decision

Use a Tailscale subnet router in AWS as the preferred developer access path from local PCs into the private `bedrock-mantle` network.
For the initial implementation, place the router EC2 instance in a dedicated public developer-access subnet with a public IP, but expose no inbound application or SSH ports. Access to private AWS resources should be possible only through Tailscale subnet routes, with emergency/administrative access through AWS Systems Manager Session Manager.

This keeps the `bedrock-mantle` interface endpoint private while matching the intended daily UX:

- Developers must run the local Tailscale client before the private endpoint is reachable.
- If the local client is stopped, disconnected, or not authorized by Tailscale ACLs, the endpoint is not reachable from the PC.
- AWS does not need a broad public API front door for the OpenAI-compatible Bedrock path.
- Access can be limited to the private subnet CIDRs instead of exposing application-level ingress or advertising the whole VPC CIDR.

The AWS-side Bedrock PrivateLink resources remain owned by `modules/bedrock_connectivity`. The developer access path should be implemented separately so the trust boundary is easy to review.

## Preferred shape

Minimum infrastructure:

- one small Linux EC2 instance running Tailscale in a dedicated public developer-access subnet
- a public IP on the subnet router so Tailscale can make direct peer connections where possible
- IP forwarding enabled on that instance
- Tailscale route advertisement for the private subnet CIDRs created by `modules/network`
- Tailscale ACLs restricting who can use the advertised route
- security group inbound rules set to none by default
- security group egress that allows required Tailscale outbound connectivity
- AWS Systems Manager Session Manager for administrative access instead of inbound SSH
- initial device and route approval in the Tailscale admin console

The subnet router does not terminate or proxy the Bedrock API at layer 7. It only provides private network reachability from authorized local clients into the VPC.

Recommended AWS network shape:

```text
private app subnets
  - bedrock-mantle interface endpoint ENIs
  - no default internet route

developer access subnet
  - public Tailscale subnet router EC2
  - public IP for Tailscale direct connectivity
  - no inbound security group rules
  - no SSH from the internet
```

This deliberately keeps the Bedrock endpoint and private app subnets private while avoiding the extra moving parts of a NAT/firewall path that exists only for the subnet router. The public IP belongs only to the Tailscale router EC2 instance; it must not become a public application front door.

## DNS implications

The `bedrock_connectivity` module enables private DNS for the selected Bedrock interface endpoint services by default. That means AWS workloads inside the VPC can resolve the normal AWS service hostname to private endpoint addresses.

For a local PC, private DNS only works if DNS queries for the relevant AWS service names are resolved through the AWS VPC DNS path while the Tailscale client is connected. The follow-up implementation should choose one of these approaches:

- Configure Tailscale split DNS so Bedrock service names for the target region resolve through a DNS forwarder in the VPC.
- Run a small Route 53 Resolver inbound endpoint or equivalent DNS forwarder reachable over the Tailscale route.
- If DNS forwarding is intentionally deferred, document the exact private endpoint DNS name a developer should target for early testing.

The preferred final UX is split DNS, because local client code should not need special endpoint URLs beyond the normal regional service name unless the OpenAI-compatible client path requires one explicitly.

## Routing implications

The Tailscale subnet router should advertise only the routes needed for this foundation. The initial route set should be the private subnet CIDRs created by `modules/network`, not the whole VPC CIDR.

```text
10.20.0.0/20
10.20.16.0/20
10.20.32.0/20
```

Those example CIDRs come from the current default `vpc_cidr = "10.20.0.0/16"` and the network module's fixed `newbits = 4` subnet slicing. If the VPC CIDR changes, derive the advertised routes from the module output rather than hard-coding these defaults.

If the VPC grows, keep route advertisement scoped to the private subnets that contain the Bedrock endpoint and any required DNS forwarder. Do not automatically advertise every future subnet.

AWS route tables for the existing private-only VPC do not need a route back to the developer laptop because Tailscale normally handles the overlay path on the subnet router. If source NAT is disabled later for observability or policy reasons, add explicit VPC routes back to the Tailscale client CIDR through the subnet router network interface and document that as a deliberate change.

The developer-access public subnet should not change the route tables for the private app subnets. Keep internet routes scoped to the developer-access subnet so the private app subnet posture remains intact.

## Authentication and trust boundary

Trust boundary:

- AWS IAM and endpoint policies control access to Bedrock APIs.
- Security groups and routes control which network paths can reach the interface endpoint ENIs.
- Tailscale identity, device authorization, ACLs, and route approval control which local PCs can enter the private network path.
- The router EC2 public IP is reachable as an address on the internet, but it should have no inbound security group rules and no public SSH or application listener.

Recommended Tailscale posture:

- require SSO-backed user identities for developers
- require device approval for machines that can use the route
- run the AWS subnet router as a tagged device rather than a personal user-owned device
- use ACLs so only the developer group that needs Codex access can reach the advertised private subnet CIDRs on required ports, starting with HTTPS
- avoid using the subnet router as an exit node
- use AWS Systems Manager Session Manager for break-glass administration instead of opening inbound SSH
- do not use `preauthorized=true` for the initial OAuth-based router registration; approve the device and advertised routes manually in the Tailscale admin console

This design intentionally requires local client software. Without an authenticated and connected Tailscale client, the local PC has no route to the private `bedrock-mantle` endpoint.

## Cost estimate

Tailscale subnet router:

- Tailscale plan: free for personal/non-commercial use up to the current Personal plan limits, or paid per-user for team/commercial use.
- AWS compute: one small EC2 instance. A burstable Arm instance such as `t4g.nano` or `t4g.micro` is enough for low-volume developer routing.
- AWS storage: small EBS root volume.
- AWS networking: one public IPv4 address for the subnet router, internet gateway routing for the developer-access subnet, logs, and data transfer.

Approximate always-on minimum shape is low single-digit USD/month for the instance and root volume, plus public IPv4, log, and data transfer charges. This intentionally avoids NAT Gateway and AWS Network Firewall hourly charges for the initial developer-access path.

AWS Client VPN alternative:

- AWS Client VPN is managed and highly available, but it charges for endpoint association hours and active connection hours.
- It also introduces certificate or federated authentication setup, OpenVPN client profile distribution, authorization rules, and public Client VPN endpoint exposure.
- It is a better fit for a larger managed corporate remote-access pattern than for this lightweight Codex developer path.

## Start, stop, and auto-shutdown expectations

If the subnet router is EC2-based, start with a cost-safe default:

- run it only during active development windows unless daily always-on access is explicitly needed
- define a manual start/stop runbook
- add EventBridge Scheduler auto-stop at 03:00 Asia/Tokyo
- keep restart behavior documented so route advertisement and DNS forwarding recover predictably

For smoother daily Codex usage, an always-on router is acceptable if the monthly cost is explicitly accepted and monitored.

## Why not AWS Client VPN first

AWS Client VPN is viable, but it is not the preferred first implementation for this repository because:

- the UX still requires client software, but setup and certificate/profile distribution are heavier
- minimum managed-service hourly charges are higher than a tiny router for one or a few developers
- it creates a public AWS VPN endpoint, even though the Bedrock API remains private
- it is more appropriate once there are multiple teams, formal device posture requirements, or a broader private AWS access program

## Repository boundary and next implementation step

Do not add the subnet router directly to `modules/bedrock_connectivity`. That module should stay focused on Bedrock PrivateLink endpoint resources.

The next implementation step should be one of:

- add a separate `modules/developer_access` capability module in this repository if this foundation repo is expected to own the developer access path end to end
- create a follow-up repository or stack if local developer network access should have a separate state boundary from the Bedrock PrivateLink foundation

Preferred next issue:

- implement a `developer_access` module in this repository's existing root state for a public-subnet Tailscale subnet router, including dedicated subnet/route table, internet gateway routing scoped to that subnet, IAM instance profile, security group with no inbound rules, bootstrap/user data, route advertisement, OAuth client secret retrieval from AWS Secrets Manager, DNS forwarding decision, start/stop runbook, and auto-shutdown behavior

That implementation should remain separate from ULT-11 so AWS-side PrivateLink work and local-PC reachability can be reviewed independently.

## External references

- Tailscale pricing: https://tailscale.com/pricing
- Tailscale free plan notes: https://tailscale.com/docs/reference/free-plans-discounts
- Tailscale AWS subnet router guide: https://tailscale.com/docs/install/cloud/aws
- Tailscale AWS reference architecture: https://tailscale.com/docs/reference/reference-architectures/aws
- Tailscale firewall ports: https://tailscale.com/docs/reference/faq/firewall-ports
- AWS Client VPN overview and pricing model: https://docs.aws.amazon.com/vpn/latest/clientvpn-admin/what-is.html
- AWS VPN pricing: https://aws.amazon.com/vpn/pricing/
- Amazon EC2 On-Demand pricing: https://aws.amazon.com/ec2/pricing/on-demand/
