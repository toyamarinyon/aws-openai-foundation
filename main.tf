data "aws_ssoadmin_instances" "current" {}

locals {
  identity_center_instance_arn = one(data.aws_ssoadmin_instances.current.arns)
  identity_store_id            = one(data.aws_ssoadmin_instances.current.identity_store_ids)

  groups = {
    aws_administrators = {
      description = "Administrator group for the target account baseline."
    }
  }

  users = {
    (var.initial_human_user.user_name) = {
      email       = var.initial_human_user.email
      given_name  = var.initial_human_user.given_name
      family_name = var.initial_human_user.family_name
    }
  }

  group_memberships = [
    {
      group_name = "aws_administrators"
      user_name  = var.initial_human_user.user_name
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
