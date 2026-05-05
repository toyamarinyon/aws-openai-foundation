data "aws_ssoadmin_instances" "current" {}

locals {
  identity_center_instance_arn = one(data.aws_ssoadmin_instances.current.arns)
  identity_store_id            = one(data.aws_ssoadmin_instances.current.identity_store_ids)

  groups = {
    aws_administrators = {
      description = "Administrator group for the target account baseline."
    }
  }

  users = var.users

  group_memberships = [
    for user_name in keys(var.users) : {
      group_name = "aws_administrators"
      user_name  = user_name
    }
  ]

  permission_sets = {
    administrator_access = {
      description      = "Full administrator access for account operators."
      session_duration = "PT8H"
      managed_policies = ["arn:aws:iam::aws:policy/AdministratorAccess"]
    }
  }

  group_assignments = [
    {
      group_name          = "aws_administrators"
      permission_set_name = "administrator_access"
    }
  ]
}

module "network" {
  source = "./modules/network"

  name_prefix = var.network_name_prefix
  vpc_cidr    = var.vpc_cidr

  tags = {
    ManagedBy = "Terraform"
  }
}

module "bedrock_connectivity" {
  source = "./modules/bedrock_connectivity"

  name_prefix        = var.network_name_prefix
  region             = var.aws_region
  vpc_id             = module.network.vpc_id
  vpc_cidr           = module.network.vpc_cidr
  private_subnet_ids = module.network.private_subnet_ids

  tags = {
    ManagedBy = "Terraform"
  }
}

module "developer_access" {
  source = "./modules/developer_access"

  name_prefix                       = var.network_name_prefix
  vpc_id                            = module.network.vpc_id
  private_subnet_ids                = module.network.private_subnet_ids
  private_subnet_cidrs              = [for az in sort(keys(module.network.private_subnet_cidrs)) : module.network.private_subnet_cidrs[az]]
  developer_access_subnet_cidr      = var.developer_access_subnet_cidr
  tailscale_oauth_client_secret_arn = var.developer_access_tailscale_oauth_client_secret_arn
  enable_router_instance            = false

  tags = {
    ManagedBy = "Terraform"
  }
}

module "identity_center" {
  source = "./modules/identity_center"

  identity_store_id = local.identity_store_id
  instance_arn      = local.identity_center_instance_arn
  target_account_id = var.target_account_id
  groups            = local.groups
  users             = local.users
  group_memberships = local.group_memberships
  permission_sets   = local.permission_sets
  group_assignments = local.group_assignments
}
