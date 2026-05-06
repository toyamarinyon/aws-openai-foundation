# `identity_center` module

This module manages a narrow IAM Identity Center baseline for a single AWS account.

## Purpose

Use this module when you want to define:

- IAM Identity Center users in one identity store
- IAM Identity Center groups in one identity store
- IAM Identity Center user-to-group memberships
- IAM Identity Center permission sets in one instance
- AWS-managed and optional inline policy attachments for those permission sets
- AWS account assignments for groups into one target AWS account

This module intentionally does not manage:

- Legacy IAM users, groups, or roles
- Root-account protections
- Non-Identity-Center IAM cleanup
- Customer-managed policy attachments
- Multi-account fan-out from a single module call
- User-based account assignments

## How this repository uses the module

In this repository, the module is normally composed by the root module rather than called directly by hand.

The repository root:

- discovers the active IAM Identity Center instance with `aws_ssoadmin_instances`
- resolves `instance_arn` and `identity_store_id` with `one(...)`
- passes those values into this module
- defines the concrete groups, permission sets, and assignments for the target account

That means the typical workflow in this repository is:

- update the repository root configuration
- run Terraform from the repository root

A representative root-level composition looks like this:

```hcl
data "aws_ssoadmin_instances" "current" {}

locals {
  identity_center_instance_arn = one(data.aws_ssoadmin_instances.current.arns)
  identity_store_id            = one(data.aws_ssoadmin_instances.current.identity_store_ids)
}

module "identity_center" {
  source = "./modules/identity_center"

  identity_store_id = local.identity_store_id
  instance_arn      = local.identity_center_instance_arn
  target_account_id = var.target_account_id

  groups = {
    aws_administrators = {
      description = "Administrator group for the target account."
    }
  }

  users = {
    satoshi = {
      email       = "satoshi@example.com"
      given_name  = "Satoshi"
      family_name = "Yamamoto"
    }
  }

  group_memberships = [
    {
      group_name = "aws_administrators"
      user_name  = "satoshi"
    }
  ]

  permission_sets = {
    administrator_access = {
      description      = "Full administrator access."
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
```

## Direct module example

If you publish or reuse this module outside the repository root, a minimal direct call looks like this:

```hcl
module "identity_center" {
  source = "path/to/modules/identity_center"

  identity_store_id = "d-1234567890"
  instance_arn      = "arn:aws:sso:::instance/ssoins-1234567890abcdef"
  target_account_id = "123456789012"

  groups = {
    aws_administrators = {
      description = "Administrator group for the target account."
    }
  }

  users = {
    satoshi = {
      email       = "satoshi@example.com"
      given_name  = "Satoshi"
      family_name = "Yamamoto"
    }
  }

  group_memberships = [
    {
      group_name = "aws_administrators"
      user_name  = "satoshi"
    }
  ]

  permission_sets = {
    administrator_access = {
      description      = "Full administrator access."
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
```

## Inputs

This module expects:

- `identity_store_id`
  - the identity store used for IAM Identity Center groups
- `instance_arn`
  - the IAM Identity Center instance ARN used for permission sets and assignments
- `target_account_id`
  - the AWS account that receives the assignments created by this module
- `groups`
  - a map keyed by group display name
- `users`
  - a map keyed by IAM Identity Center user name
- `group_memberships`
  - a list of user-to-group memberships
- `permission_sets`
  - a map keyed by permission set name
- `group_assignments`
  - a list of group-to-permission-set assignments for the target account

## Current behavior

This module currently creates:

- one `aws_identitystore_group` per entry in `groups`
- one `aws_identitystore_user` per entry in `users`
- one `aws_identitystore_group_membership` per entry in `group_memberships`
- one `aws_ssoadmin_permission_set` per entry in `permission_sets`
- zero or more `aws_ssoadmin_managed_policy_attachment` resources per permission set
- zero or one `aws_ssoadmin_permission_set_inline_policy` resource per permission set when `inline_policy` is provided
- one `aws_ssoadmin_account_assignment` per entry in `group_assignments`

Assignment behavior is intentionally narrow:

- assignments are always for `principal_type = "GROUP"`
- assignments always target `target_type = "AWS_ACCOUNT"`
- assignments always target the single `target_account_id` provided to the module

## Assumptions

- The IAM Identity Center instance already exists.
- The target AWS account already exists.
- Permission sets support managed policies, inline policies, or both.
- The caller provides groups and permission sets with matching names referenced by `group_assignments`.
- The caller is intentionally managing one target account per module invocation.

## Outputs

This module exposes:

- `group_ids`
  - map of group display names to IAM Identity Center group IDs
- `user_ids`
  - map of user names to IAM Identity Center user IDs
- `permission_set_arns`
  - map of permission set names to permission set ARNs
