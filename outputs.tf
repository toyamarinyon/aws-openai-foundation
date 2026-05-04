output "group_ids" {
  description = "Map of group display names to IAM Identity Center group IDs."
  value       = module.identity_center.group_ids
}

output "permission_set_arns" {
  description = "Map of permission set names to permission set ARNs."
  value       = module.identity_center.permission_set_arns
}

output "user_ids" {
  description = "Map of user names to IAM Identity Center user IDs."
  value       = module.identity_center.user_ids
}
