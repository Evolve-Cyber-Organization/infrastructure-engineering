locals {
  # First 3 availability zones in the region
  azs = slice(data.aws_availability_zones.available.names, 0, 3)

  # 10.x.1-3.0/24 private, 10.x.101-103.0/24 public
  private_subnets = [for i in range(3) : cidrsubnet(var.cidr, 8, i + 1)]
  public_subnets  = [for i in range(3) : cidrsubnet(var.cidr, 8, i + 101)]
}
