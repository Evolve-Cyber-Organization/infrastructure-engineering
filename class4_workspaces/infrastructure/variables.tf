# Values come from workspace variables (set by ../setup)
variable "environment" {
  description = "Environment name, for example dev"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "enable_nat" {
  description = "One NAT gateway, so servers in private subnets can reach the internet (~$0.045/hour)"
  type        = bool
  default     = false
}
