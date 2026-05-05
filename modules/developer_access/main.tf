locals {
  developer_access_availability_zones = keys(var.private_subnet_ids)
  developer_access_az                 = var.developer_access_subnet_az != null && length(var.developer_access_subnet_az) > 0 ? var.developer_access_subnet_az : sort(local.developer_access_availability_zones)[0]

  private_route_cidrs = join(",", var.private_subnet_cidrs)

  tailscale_user_data = <<-EOT
#!/bin/bash
set -euxo pipefail

export AWS_DEFAULT_REGION="${data.aws_region.current.region}"

curl -fsSL https://tailscale.com/install.sh | sh

systemctl enable --now tailscaled

AUTH_KEY=$(aws secretsmanager get-secret-value \
  --region "${data.aws_region.current.region}" \
  --secret-id '${var.tailscale_oauth_client_secret_arn}' \
  --query 'SecretString' \
  --output text)

cat >/etc/sysctl.d/99-tailscale-forwarding.conf <<'EOF'
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 0
EOF
sysctl --system

if tailscale status >/dev/null 2>&1; then
  tailscale down || true
fi

if ! tailscale up \
  --auth-key "$${AUTH_KEY}" \
  --hostname '${var.tailscale_hostname}' \
  --advertise-routes='${local.private_route_cidrs}' \
  --advertise-tags='${var.tailscale_advertise_tags}' \
  --snat-subnet-routes=true \
  --accept-dns=false \
  --ssh=false \
  --reset; then
  echo "tailscale up failed" >&2
  exit 1
fi
EOT
}

data "aws_region" "current" {}

data "aws_ssm_parameter" "al2023_ami" {
  count           = var.enable_router_instance ? 1 : 0
  name            = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
  with_decryption = true
}

resource "aws_internet_gateway" "developer_access" {
  vpc_id = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-developer-access-igw"
  })
}

resource "aws_subnet" "developer_access" {
  vpc_id                  = var.vpc_id
  availability_zone       = local.developer_access_az
  cidr_block              = var.developer_access_subnet_cidr
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-developer-access-${local.developer_access_az}"
    Tier = "developer-access"
  })
}

resource "aws_route_table" "developer_access" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.developer_access.id
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-developer-access-rt-${local.developer_access_az}"
    Tier = "developer-access"
  })
}

resource "aws_route_table_association" "developer_access" {
  subnet_id      = aws_subnet.developer_access.id
  route_table_id = aws_route_table.developer_access.id
}

resource "aws_security_group" "developer_access" {
  name        = "${var.name_prefix}-developer-access"
  description = "No inbound rules; SSM + Tailscale subnet routing only."
  vpc_id      = var.vpc_id

  egress {
    description = "Allow TCP 443 for Tailscale control plane, AWS API calls (SSM), and package repositories."
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow UDP 3478 for Tailscale STUN/relaying control."
    from_port   = 3478
    to_port     = 3478
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow UDP 41641 for direct Tailscale WireGuard transport."
    from_port   = 41641
    to_port     = 41641
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-developer-access-sg"
    Tier = "developer-access"
  })
}

resource "aws_iam_role" "developer_access" {
  name = "${var.name_prefix}-developer-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = { Service = "ec2.amazonaws.com" }
        Effect    = "Allow"
        Sid       = ""
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "tailscale_secret_access" {
  name = "${var.name_prefix}-developer-access-secret-access"
  role = aws_iam_role.developer_access.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Effect   = "Allow"
        Resource = var.tailscale_oauth_client_secret_arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.developer_access.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "developer_access" {
  name = "${var.name_prefix}-developer-access-profile"
  role = aws_iam_role.developer_access.name
}

resource "aws_instance" "developer_router" {
  count = var.enable_router_instance ? 1 : 0

  ami                         = data.aws_ssm_parameter.al2023_ami[0].value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.developer_access.id
  vpc_security_group_ids      = [aws_security_group.developer_access.id]
  iam_instance_profile        = aws_iam_instance_profile.developer_access.name
  associate_public_ip_address = true
  source_dest_check           = false

  user_data = local.tailscale_user_data

  depends_on = [
    aws_iam_role_policy.tailscale_secret_access,
    aws_iam_role_policy_attachment.ssm_core
  ]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
    tags = merge(var.tags, {
      Name = "${var.name_prefix}-developer-access-root"
    })
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-developer-access-router"
    Role = "developer-router"
  })
}

resource "aws_iam_role" "scheduler" {
  count = var.enable_router_instance ? 1 : 0

  name = "${var.name_prefix}-developer-access-scheduler"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = { Service = "scheduler.amazonaws.com" }
        Effect    = "Allow"
        Sid       = ""
      }
    ]
  })
}

resource "aws_iam_role_policy" "scheduler_stop" {
  count = var.enable_router_instance ? 1 : 0

  name = "${var.name_prefix}-developer-access-stop"
  role = aws_iam_role.scheduler[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["ec2:StopInstances"]
        Effect   = "Allow"
        Resource = aws_instance.developer_router[0].arn
      }
    ]
  })
}

resource "aws_scheduler_schedule" "developer_access_stop" {
  count = var.auto_stop_schedule_enabled && var.enable_router_instance ? 1 : 0

  name = "${var.name_prefix}-developer-access-stop"
  flexible_time_window {
    mode = "OFF"
  }
  schedule_expression          = var.auto_stop_schedule_expression
  schedule_expression_timezone = var.auto_stop_schedule_timezone

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ec2:stopInstances"
    role_arn = aws_iam_role.scheduler[0].arn

    input = jsonencode({
      InstanceIds = [aws_instance.developer_router[0].id]
    })
  }
}
