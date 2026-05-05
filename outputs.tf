output "group_ids" {
  description = "Map of group display names to IAM Identity Center group IDs."
  value       = module.identity_center.group_ids
}

output "permission_set_arns" {
  description = "Map of permission set names to permission set ARNs."
  value       = module.identity_center.permission_set_arns
}

output "user_ids" {
  description = "Map of user names to IAM Identity Center user IDs."
  value       = module.identity_center.user_ids
}

output "vpc_id" {
  description = "VPC ID for the foundation network."
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs keyed by availability zone."
  value       = module.network.private_subnet_ids
}

output "interface_endpoint_ids" {
  description = "Interface VPC endpoint IDs keyed by service suffix."
  value       = module.bedrock_connectivity.interface_endpoint_ids
}

output "interface_endpoint_dns_entries" {
  description = "Interface VPC endpoint DNS entries keyed by service suffix."
  value       = module.bedrock_connectivity.interface_endpoint_dns_entries
}

output "interface_endpoint_security_group_id" {
  description = "Security group ID attached to the Bedrock-related interface endpoints."
  value       = module.bedrock_connectivity.interface_endpoint_security_group_id
}

output "developer_access_router_instance_id" {
  description = "EC2 instance ID for the dedicated Tailscale subnet router, or null when router provisioning is disabled."
  value       = module.developer_access.developer_router_instance_id
}

output "developer_access_router_public_ip" {
  description = "Public IPv4 address for the Tailscale subnet router, or null when router provisioning is disabled."
  value       = module.developer_access.developer_router_instance_public_ip
}

output "developer_access_subnet_id" {
  description = "ID of the dedicated public developer-access subnet."
  value       = module.developer_access.developer_access_subnet_id
}

output "developer_access_advertised_private_subnet_cidrs" {
  description = "Private subnet CIDRs advertised by the Tailscale subnet router."
  value       = module.developer_access.advertised_private_subnet_cidrs
}
