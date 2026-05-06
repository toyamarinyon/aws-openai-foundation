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

output "codex_bedrock_aws_profile_name" {
  description = "AWS CLI profile name expected by local Codex configuration."
  value       = "codex-bedrock"
}

output "codex_bedrock_region" {
  description = "AWS region for the Codex Amazon Bedrock local provider."
  value       = var.aws_region
}

output "codex_bedrock_model" {
  description = "Model name for Codex Amazon Bedrock usage."
  value       = "openai.gpt-oss-120b-1:0"
}

output "codex_bedrock_permission_set_arn" {
  description = "Permission set ARN for local Codex IAM Identity Center access."
  value       = module.identity_center.permission_set_arns["codex_bedrock_access"]
}
