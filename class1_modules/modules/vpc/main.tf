module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = var.name
  cidr = var.cidr
  azs  = local.azs

  private_subnets = local.private_subnets
  public_subnets  = local.public_subnets

  # NAT gateway: lets servers in private subnets reach the internet (outbound only).
  # One NAT for the whole VPC keeps the cost down (~$0.045 per hour).
  enable_nat_gateway = var.enable_nat
  single_nat_gateway = true
  enable_vpn_gateway = false
}
