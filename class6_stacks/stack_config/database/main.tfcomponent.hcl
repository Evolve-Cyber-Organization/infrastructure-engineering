# MySQL for WordPress, in the private subnets of the infrastructure stack's VPC.

component "db_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  inputs = {
    name                = "wordpress-${var.environment}-db"
    description         = "MySQL from inside the VPC only"
    vpc_id              = var.vpc_id
    ingress_rules       = ["mysql-tcp"]
    ingress_cidr_blocks = [var.vpc_cidr]
  }

  providers = {
    aws = provider.aws.this
  }
}

component "rds" {
  source  = "app.terraform.io/Sadykov/rds/aws"
  version = "~> 1.0"

  inputs = {
    name              = "wordpress-${var.environment}"
    subnet_ids        = var.private_subnets
    security_group_id = component.db_sg.security_group_id
  }

  providers = {
    aws = provider.aws.this
  }
}
