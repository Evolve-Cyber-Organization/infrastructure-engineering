variable "name" {
  description = "Name of the VPC"
  type        = string
}

variable "cidr" {
  description = "CIDR block of the VPC, for example 10.10.0.0/16"
  type        = string
}
