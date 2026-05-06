variable "identity_store_id" {
  type        = string
  description = "Identity Store ID for the IAM Identity Center instance."

  validation {
    condition     = length(var.identity_store_id) > 0
    error_message = "identity_store_id must not be empty."
  }
}

variable "instance_arn" {
  type        = string
  description = "IAM Identity Center instance ARN."

  validation {
    condition     = length(var.instance_arn) > 0
    error_message = "instance_arn must not be empty."
  }
}

variable "target_account_id" {
  type        = string
  description = "AWS account ID receiving IAM Identity Center assignments."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.target_account_id))
    error_message = "target_account_id must be a 12-digit AWS account ID."
  }
}

variable "groups" {
  type = map(object({
    description = string
  }))
  description = "Groups to create in IAM Identity Center keyed by display name."

  validation {
    condition     = length(var.groups) > 0
    error_message = "groups must include at least one IAM Identity Center group."
  }
}

variable "users" {
  type = map(object({
    email       = string
    given_name  = string
    family_name = string
  }))
  description = "Users to create in IAM Identity Center keyed by user_name."
  default     = {}

  validation {
    condition = alltrue([
      for user in values(var.users) :
      can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", user.email))
    ])
    error_message = "Each user email must be a valid email address."
  }
}

variable "permission_sets" {
  type = map(object({
    description      = string
    session_duration = string
    managed_policies = optional(list(string), [])
    inline_policy    = optional(string)
  }))
  description = "Permission sets to create keyed by permission set name."

  validation {
    condition = alltrue([
      for permission_set in values(var.permission_sets) :
      length(permission_set.managed_policies) > 0 || (permission_set.inline_policy != null && trimspace(permission_set.inline_policy) != "")
    ])
    error_message = "Each permission set must include at least one managed policy ARN or inline_policy."
  }

  validation {
    condition = alltrue([
      for permission_set in values(var.permission_sets) :
      permission_set.inline_policy == null || can(jsondecode(permission_set.inline_policy))
    ])
    error_message = "If provided, inline_policy must be valid JSON."
  }

  validation {
    condition = alltrue([
      for permission_set in values(var.permission_sets) :
      can(regex("^PT", permission_set.session_duration))
    ])
    error_message = "Each permission set session_duration must use an ISO-8601 duration such as PT8H."
  }
}

variable "group_memberships" {
  type = list(object({
    group_name = string
    user_name  = string
  }))
  description = "User-to-group memberships for IAM Identity Center groups."
  default     = []

  validation {
    condition = alltrue([
      for membership in var.group_memberships :
      contains(keys(var.groups), membership.group_name)
    ])
    error_message = "Each group membership must reference a group declared in groups."
  }

  validation {
    condition = alltrue([
      for membership in var.group_memberships :
      contains(keys(var.users), membership.user_name)
    ])
    error_message = "Each group membership must reference a user declared in users."
  }
}

variable "group_assignments" {
  type = list(object({
    group_name          = string
    permission_set_name = string
  }))
  description = "Group-to-permission-set assignments for the target account."

  validation {
    condition = alltrue([
      for assignment in var.group_assignments :
      contains(keys(var.groups), assignment.group_name)
    ])
    error_message = "Each group assignment must reference a group declared in groups."
  }

  validation {
    condition = alltrue([
      for assignment in var.group_assignments :
      contains(keys(var.permission_sets), assignment.permission_set_name)
    ])
    error_message = "Each group assignment must reference a permission set declared in permission_sets."
  }
}
