variable "name" {
  description = "Name of the VPC"
  type        = string
}

variable "cidr" {
  description = "CIDR block of the VPC, for example 10.10.0.0/16"
  type        = string
}

variable "enable_nat" {
  description = "Create one NAT gateway, so private subnets can reach the internet. Costs about $0.045 per hour."
  type        = bool
  default     = false
}
