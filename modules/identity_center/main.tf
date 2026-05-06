resource "aws_identitystore_group" "this" {
  for_each = var.groups

  identity_store_id = var.identity_store_id
  display_name      = each.key
  description       = each.value.description
}

resource "aws_identitystore_user" "this" {
  for_each = var.users

  identity_store_id = var.identity_store_id
  user_name         = each.key
  display_name      = "${each.value.given_name} ${each.value.family_name}"

  name {
    given_name  = each.value.given_name
    family_name = each.value.family_name
  }

  emails {
    value   = each.value.email
    primary = true
  }
}

resource "aws_identitystore_group_membership" "this" {
  for_each = {
    for membership in var.group_memberships :
    "${membership.group_name}|${membership.user_name}" => membership
  }

  identity_store_id = var.identity_store_id
  group_id          = aws_identitystore_group.this[each.value.group_name].group_id
  member_id         = aws_identitystore_user.this[each.value.user_name].user_id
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

  permission_set_inline_policies = {
    for permission_set_name, permission_set in var.permission_sets :
    permission_set_name => trimspace(permission_set.inline_policy)
    if permission_set.inline_policy != null && trimspace(permission_set.inline_policy) != ""
  }
}

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  for_each = {
    for attachment in local.permission_set_managed_policy_attachments : attachment.key => attachment
  }

  instance_arn       = var.instance_arn
  managed_policy_arn = each.value.policy_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.permission_set_name].arn
}

resource "aws_ssoadmin_permission_set_inline_policy" "this" {
  for_each = local.permission_set_inline_policies

  instance_arn       = var.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.key].arn
  inline_policy      = each.value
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
