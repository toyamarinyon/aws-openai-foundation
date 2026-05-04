variable "aws_region" {
  type        = string
  description = "AWS region for provider operations."
  default     = "ap-northeast-1"
}

variable "target_account_id" {
  type        = string
  description = "AWS account ID receiving account assignments."
}
