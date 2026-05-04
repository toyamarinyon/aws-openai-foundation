locals {
  interface_endpoint_service_names = {
    for service in var.interface_endpoint_services :
    service => "com.amazonaws.${var.region}.${service}"
  }
}

resource "aws_security_group" "interface_endpoint" {
  name        = "${var.name_prefix}-bedrock-vpce"
  description = "Security group for Bedrock PrivateLink interface endpoints (default: bedrock-mantle)"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from VPC CIDR"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "Allow all egress"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-bedrock-vpce-sg"
  })
}

resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoint_service_names

  vpc_id              = var.vpc_id
  service_name        = each.value
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = var.enable_private_dns
  subnet_ids          = values(var.private_subnet_ids)
  security_group_ids  = [aws_security_group.interface_endpoint.id]
  policy              = var.endpoint_policy_json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}-interface-endpoint"
  })
}
