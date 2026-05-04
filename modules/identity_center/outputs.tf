output "group_ids" {
  description = "Map of group display names to IAM Identity Center group IDs."
  value       = { for k, v in aws_identitystore_group.this : k => v.group_id }
}

output "permission_set_arns" {
  description = "Map of permission set names to permission set ARNs."
  value       = { for k, v in aws_ssoadmin_permission_set.this : k => v.arn }
}

output "user_ids" {
  description = "Map of user names to IAM Identity Center user IDs."
  value       = { for k, v in aws_identitystore_user.this : k => v.user_id }
}
