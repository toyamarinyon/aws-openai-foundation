data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 3)
  az_count           = length(local.availability_zones)

  private_subnet_cidrs = [
    for index in range(local.az_count) : cidrsubnet(var.vpc_cidr, 4, index)
  ]
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpc"
  })

  lifecycle {
    precondition {
      condition     = local.az_count == 3
      error_message = "The selected region must have at least 3 available availability zones."
    }

    precondition {
      condition     = can(cidrsubnet(var.vpc_cidr, 4, 2))
      error_message = "vpc_cidr must be large enough to derive 3 private subnets with fixed newbits=4."
    }
  }
}

resource "aws_subnet" "private" {
  for_each = {
    for index, az in local.availability_zones : az => {
      cidr_block = local.private_subnet_cidrs[index]
    }
  }

  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = each.value.cidr_block

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-private-${each.key}"
    Tier = "private"
  })
}

resource "aws_route_table" "private" {
  for_each = aws_subnet.private

  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-private-rt-${each.key}"
    Tier = "private"
  })
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}
