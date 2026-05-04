variable "aws_region" {
  type        = string
  description = "AWS region for provider operations."
  default     = "ap-northeast-1"
}

variable "target_account_id" {
  type        = string
  description = "AWS account ID receiving account assignments."
}

variable "initial_human_user" {
  type = object({
    user_name   = string
    email       = string
    given_name  = string
    family_name = string
  })
  description = "Initial human IAM Identity Center user to create and place into aws_administrators."
}
