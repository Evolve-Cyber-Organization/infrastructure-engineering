terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

variable "name" {
  type = string
}

variable "cidr" {
  type = string
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 3)
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = var.name
  cidr = var.cidr
  azs  = local.azs

  # 10.x.1-3.0/24 private, 10.x.101-103.0/24 public, like the vpc workspace
  private_subnets = [for i in range(3) : cidrsubnet(var.cidr, 8, i + 1)]
  public_subnets  = [for i in range(3) : cidrsubnet(var.cidr, 8, i + 101)]

  enable_nat_gateway = false
  enable_vpn_gateway = false
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "public_subnets" {
  value = module.vpc.public_subnets
}
