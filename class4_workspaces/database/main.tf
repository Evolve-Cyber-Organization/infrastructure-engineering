# Firewall: MySQL only from inside the VPC
module "db_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name                = "${local.name}-db"
  description         = "MySQL from inside the VPC only"
  vpc_id              = data.terraform_remote_state.infrastructure.outputs.vpc_id
  ingress_rules       = ["mysql-tcp"]
  ingress_cidr_blocks = [data.terraform_remote_state.infrastructure.outputs.vpc_cidr]
}

# The rds module you published in class 1
module "rds" {
  source  = "app.terraform.io/Sadykov/rds/aws"
  version = "~> 1.0"

  name              = local.name
  subnet_ids        = data.terraform_remote_state.infrastructure.outputs.private_subnets
  security_group_id = module.db_sg.security_group_id
}
