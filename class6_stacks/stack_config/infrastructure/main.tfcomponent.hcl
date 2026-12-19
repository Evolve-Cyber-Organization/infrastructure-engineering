# The network every other stack builds on.

component "vpc" {
  source  = "app.terraform.io/Sadykov/vpc/aws"
  version = "~> 1.0"

  inputs = {
    name = "wordpress-${var.environment}"
    cidr = var.vpc_cidr

    enable_nat = var.enable_nat
  }

  providers = {
    aws = provider.aws.this
  }
}
