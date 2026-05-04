variable "name_prefix" {
  type        = string
  description = "Prefix used for naming network resources."

  validation {
    condition     = length(var.name_prefix) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "region" {
  type        = string
  description = "AWS region used for endpoint service naming."

  validation {
    condition     = length(var.region) > 0
    error_message = "region must not be empty."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all network resources."
  default     = {}
}
