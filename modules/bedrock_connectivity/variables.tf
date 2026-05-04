variable "name_prefix" {
  type        = string
  description = "Prefix used for naming Bedrock connectivity resources."

  validation {
    condition     = length(var.name_prefix) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "region" {
  type        = string
  description = "AWS region used for interface endpoint service naming."

  validation {
    condition     = length(var.region) > 0
    error_message = "region must not be empty."
  }
}

variable "vpc_id" {
  type        = string
  description = "VPC ID that hosts the private Bedrock connectivity endpoints."

  validation {
    condition     = length(var.vpc_id) > 0
    error_message = "vpc_id must not be empty."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC that is allowed to reach the interface endpoints."

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR."
  }
}

variable "private_subnet_ids" {
  type        = map(string)
  description = "Private subnet IDs keyed by availability zone for interface endpoint placement."

  validation {
    condition     = length(var.private_subnet_ids) > 0
    error_message = "private_subnet_ids must not be empty."
  }
}

variable "enable_private_dns" {
  type        = bool
  description = "Whether to enable private DNS for the Bedrock-related interface endpoints."
  default     = true
}

variable "interface_endpoint_services" {
  type        = set(string)
  description = "Bedrock-related AWS PrivateLink interface endpoint service suffixes to create."
  default = [
    "bedrock-mantle",
  ]

  validation {
    condition = length(setsubtract(
      var.interface_endpoint_services,
      toset([
        "bedrock",
        "bedrock-runtime",
        "bedrock-mantle",
        "bedrock-agent",
        "bedrock-agent-runtime",
      ])
    )) == 0
    error_message = "interface_endpoint_services may only include supported Bedrock service suffixes documented for AWS PrivateLink."
  }
}

variable "endpoint_policy_json" {
  type        = string
  description = "Optional custom VPC endpoint policy JSON. If null, AWS default endpoint policy behavior is used."
  default     = null

  validation {
    condition     = var.endpoint_policy_json == null || can(jsondecode(var.endpoint_policy_json))
    error_message = "endpoint_policy_json must be valid JSON when set."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all Bedrock connectivity resources."
  default     = {}
}
