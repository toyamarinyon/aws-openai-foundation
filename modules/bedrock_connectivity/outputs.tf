output "interface_endpoint_ids" {
  description = "Map of Bedrock PrivateLink interface endpoint IDs keyed by service suffix (default scope: bedrock-mantle)."
  value       = { for service, endpoint in aws_vpc_endpoint.interface : service => endpoint.id }
}

output "interface_endpoint_dns_entries" {
  description = "Map of Bedrock PrivateLink interface endpoint DNS entries keyed by service suffix (default scope: bedrock-mantle)."
  value       = { for service, endpoint in aws_vpc_endpoint.interface : service => endpoint.dns_entry }
}

output "interface_endpoint_security_group_id" {
  description = "Security group ID attached to Bedrock PrivateLink interface endpoints (default scope: bedrock-mantle)."
  value       = aws_security_group.interface_endpoint.id
}
