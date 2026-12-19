# The vpc module you published in class 1
module "vpc" {
  source  = "app.terraform.io/Sadykov/vpc/aws"
  version = "~> 1.0"

  name = local.name
  cidr = var.vpc_cidr

  enable_nat = var.enable_nat
}
