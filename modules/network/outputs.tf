output "vpc_id" {
  description = "VPC ID for the private-first foundation network."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block assigned to the VPC."
  value       = aws_vpc.main.cidr_block
}

output "private_subnet_ids" {
  description = "Map of private subnet IDs keyed by availability zone."
  value       = { for az, subnet in aws_subnet.private : az => subnet.id }
}

output "private_route_table_ids" {
  description = "Map of private route table IDs keyed by availability zone."
  value       = { for az, route_table in aws_route_table.private : az => route_table.id }
}

output "vpc_endpoint_security_group_id" {
  description = "Security group ID used by interface VPC endpoints."
  value       = aws_security_group.vpce.id
}

output "interface_endpoint_ids" {
  description = "Map of interface VPC endpoint IDs keyed by service suffix."
  value       = { for service, endpoint in aws_vpc_endpoint.interface : service => endpoint.id }
}
