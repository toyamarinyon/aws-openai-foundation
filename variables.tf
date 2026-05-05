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

variable "developer_access_subnet_cidr" {
  type        = string
  description = "CIDR block for the dedicated public developer-access subnet."

  validation {
    condition     = can(cidrhost(var.developer_access_subnet_cidr, 0))
    error_message = "developer_access_subnet_cidr must be a valid IPv4 CIDR."
  }
}

variable "developer_access_tailscale_oauth_client_secret_arn" {
  type        = string
  description = "ARN for the Secrets Manager secret containing the Tailscale OAuth client secret used by bootstrap."
  sensitive   = true

  validation {
    condition     = can(regex("^arn:aws:secretsmanager:", var.developer_access_tailscale_oauth_client_secret_arn))
    error_message = "developer_access_tailscale_oauth_client_secret_arn must be a valid Secrets Manager ARN."
  }
}
