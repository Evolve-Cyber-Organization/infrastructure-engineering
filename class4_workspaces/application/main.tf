# Firewall: HTTP and HTTPS from the internet
module "web_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name                = "${local.name}-web"
  description         = "HTTP and HTTPS from the internet"
  vpc_id              = data.terraform_remote_state.infrastructure.outputs.vpc_id
  ingress_rules       = ["http-80-tcp", "https-443-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules        = ["all-all"]
}

# The asg module you published in class 1: one WordPress web server
module "asg" {
  source  = "app.terraform.io/Sadykov/asg/aws"
  version = "~> 1.0"

  name                   = local.name
  subnet_ids             = var.private_servers ? data.terraform_remote_state.infrastructure.outputs.private_subnets : data.terraform_remote_state.infrastructure.outputs.public_subnets
  public_ip              = !var.private_servers
  enable_ssm             = var.enable_ssm
  security_group_id      = module.web_sg.security_group_id
  instance_type          = var.instance_type
  db_endpoint            = data.terraform_remote_state.database.outputs.db_endpoint
  db_password_secret_arn = data.terraform_remote_state.database.outputs.db_password_secret_arn
  ssh_public_key         = var.ssh_public_key
  ssh_allowed_cidr       = var.ssh_allowed_cidr
}
