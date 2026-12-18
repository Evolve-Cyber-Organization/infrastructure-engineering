# The network every other stack builds on.

component "vpc" {
  source = "../../modules/vpc"

  inputs = {
    name = "wordpress-${var.environment}"
    cidr = var.vpc_cidr
  }

  providers = {
    aws = provider.aws.this
  }
}
