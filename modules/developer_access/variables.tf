variable "name_prefix" {
  type        = string
  description = "Prefix used for naming developer access resources."

  validation {
    condition     = length(var.name_prefix) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "vpc_id" {
  type        = string
  description = "Target VPC ID for the developer access subnet and instance."

  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "vpc_id must be a valid VPC identifier."
  }
}

variable "private_subnet_ids" {
  type        = map(string)
  description = "Private subnet IDs keyed by availability zone."

  validation {
    condition     = length(var.private_subnet_ids) > 0
    error_message = "private_subnet_ids must include at least one subnet for AZ alignment and output routing."
  }
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs to advertise as Tailscale subnet routes."

  validation {
    condition = length(var.private_subnet_cidrs) > 0 && alltrue([
      for cidr in var.private_subnet_cidrs : can(cidrhost(cidr, 0))
    ])
    error_message = "All entries in private_subnet_cidrs must be valid IPv4 CIDRs."
  }
}

variable "developer_access_subnet_cidr" {
  type        = string
  description = "CIDR block for the dedicated public developer access subnet."

  validation {
    condition     = can(cidrhost(var.developer_access_subnet_cidr, 0))
    error_message = "developer_access_subnet_cidr must be a valid IPv4 CIDR."
  }
}

variable "developer_access_subnet_az" {
  type        = string
  description = "Optional explicit availability zone for the developer access subnet. If omitted, uses the first AZ from private_subnet_ids."
  default     = null
}

variable "tailscale_oauth_client_secret_arn" {
  type        = string
  description = "Secrets Manager ARN that contains the Tailscale OAuth client secret string."
  sensitive   = true

  validation {
    condition     = can(regex("^arn:aws:secretsmanager:", var.tailscale_oauth_client_secret_arn))
    error_message = "tailscale_oauth_client_secret_arn must be a valid Secrets Manager ARN."
  }
}

variable "tailscale_advertise_tags" {
  type        = string
  description = "Comma-separated Tailscale tags to apply to the subnet router device."
  default     = "tag:subnet-router"
}

variable "tailscale_hostname" {
  type        = string
  description = "Stable hostname for the Tailscale node."
  default     = "foundation-developer-router"

  validation {
    condition     = length(var.tailscale_hostname) > 0
    error_message = "tailscale_hostname must not be empty."
  }
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for the Tailscale subnet router."
  default     = "t4g.nano"

  validation {
    condition     = contains(["t4g.nano", "t4g.micro"], var.instance_type)
    error_message = "instance_type must be either t4g.nano or t4g.micro."
  }
}

variable "enable_router_instance" {
  type        = bool
  description = "Create the dedicated EC2 router instance and any resources that depend on it (such as auto-stop scheduling)."
  default     = false
}

variable "auto_stop_schedule_enabled" {
  type        = bool
  description = "Whether to enable daily auto-stop using EventBridge Scheduler."
  default     = true
}

variable "auto_stop_schedule_expression" {
  type        = string
  description = "Cron expression for the auto-stop schedule."
  default     = "cron(0 3 * * ? *)"
}

variable "auto_stop_schedule_timezone" {
  type        = string
  description = "Timezone for EventBridge Scheduler cron evaluation."
  default     = "Asia/Tokyo"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all developer access resources."
  default     = {}
}
