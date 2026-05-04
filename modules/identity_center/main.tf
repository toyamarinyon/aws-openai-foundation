resource "aws_identitystore_group" "this" {
  for_each = var.groups

  identity_store_id = var.identity_store_id
  display_name      = each.key
  description       = each.value.description
}

resource "aws_ssoadmin_permission_set" "this" {
  for_each = var.permission_sets

  instance_arn     = var.instance_arn
  name             = each.key
  description      = each.value.description
  session_duration = each.value.session_duration
}

locals {
  permission_set_managed_policy_attachments = flatten([
    for permission_set_name, permission_set in var.permission_sets : [
      for policy_arn in permission_set.managed_policies : {
        key                 = "${permission_set_name}|${policy_arn}"
        permission_set_name = permission_set_name
        policy_arn          = policy_arn
      }
    ]
  ])
}

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  for_each = {
    for attachment in local.permission_set_managed_policy_attachments : attachment.key => attachment
  }

  instance_arn       = var.instance_arn
  managed_policy_arn = each.value.policy_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.permission_set_name].arn
}

resource "aws_ssoadmin_account_assignment" "group" {
  for_each = {
    for assignment in var.group_assignments :
    "${assignment.group_name}|${assignment.permission_set_name}" => assignment
  }

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.permission_set_name].arn

  principal_id   = aws_identitystore_group.this[each.value.group_name].group_id
  principal_type = "GROUP"

  target_id   = var.target_account_id
  target_type = "AWS_ACCOUNT"
}
