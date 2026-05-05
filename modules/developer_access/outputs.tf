output "developer_access_subnet_id" {
  description = "ID of the dedicated public developer access subnet."
  value       = aws_subnet.developer_access.id
}

output "developer_access_route_table_id" {
  description = "ID of the developer access route table containing internet route."
  value       = aws_route_table.developer_access.id
}

output "developer_router_instance_id" {
  description = "EC2 instance ID for the Tailscale subnet router, or null when `enable_router_instance` is false."
  value       = var.enable_router_instance ? aws_instance.developer_router[0].id : null
}

output "developer_router_instance_public_ip" {
  description = "Public IP for the Tailscale subnet router, or null when `enable_router_instance` is false."
  value       = var.enable_router_instance ? aws_instance.developer_router[0].public_ip : null
}

output "advertised_private_subnet_cidrs" {
  description = "CIDRs advertised as Tailscale subnet routes."
  value       = var.private_subnet_cidrs
}
