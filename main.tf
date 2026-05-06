data "aws_ssoadmin_instances" "current" {}

locals {
  identity_center_instance_arn = one(data.aws_ssoadmin_instances.current.arns)
  identity_store_id            = one(data.aws_ssoadmin_instances.current.identity_store_ids)

  groups = {
    aws_administrators = {
      description = "Administrator group for the target account baseline."
    }
    codex_bedrock_users = {
      description = "Operators using local Codex via IAM Identity Center for Bedrock."
    }
  }

  users = var.users

  group_memberships = concat(
    [
      for user_name in keys(var.users) : {
        group_name = "aws_administrators"
        user_name  = user_name
      }
    ],
    [
      for user_name in keys(var.users) : {
        group_name = "codex_bedrock_users"
        user_name  = user_name
      }
    ]
  )

  group_assignments = [
    {
      group_name          = "aws_administrators"
      permission_set_name = "administrator_access"
    },
    {
      group_name          = "codex_bedrock_users"
      permission_set_name = "codex_bedrock_access"
    }
  ]

  permission_sets = {
    administrator_access = {
      description      = "Full administrator access for account operators."
      session_duration = "PT8H"
      managed_policies = ["arn:aws:iam::aws:policy/AdministratorAccess"]
    }
    codex_bedrock_access = {
      description      = "Least-privilege Amazon Bedrock access for local Codex."
      session_duration = "PT4H"
      inline_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "BedrockModelAccess"
            Effect = "Allow"
            Action = [
              "bedrock:GetFoundationModel",
              "bedrock:ListFoundationModels",
              "bedrock:InvokeModel",
              "bedrock:InvokeModelWithResponseStream",
              "bedrock-mantle:CreateInference",
            ]
            Resource = "*"
          }
        ]
      })
    }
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
