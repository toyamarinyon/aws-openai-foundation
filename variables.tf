variable "aws_region" {
  type        = string
  description = "AWS region for provider operations."
  default     = "ap-northeast-1"
}

variable "target_account_id" {
  type        = string
  description = "AWS account ID receiving account assignments."
}

variable "users" {
  type = map(object({
    email       = string
    given_name  = string
    family_name = string
  }))
  description = "IAM Identity Center users to create keyed by user_name."
}

variable "network_name_prefix" {
  type        = string
  description = "Prefix used for network resource naming."
  default     = "foundation"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the foundation VPC."
  default     = "10.20.0.0/16"
}
