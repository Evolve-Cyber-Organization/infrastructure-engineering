# The WordPress web server: a firewall, and an Auto Scaling group with 1 server.

component "web_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  inputs = {
    name                = "wordpress-${var.environment}-web"
    description         = "HTTP and HTTPS from the internet"
    vpc_id              = var.vpc_id
    ingress_rules       = ["http-80-tcp", "https-443-tcp"]
    ingress_cidr_blocks = ["0.0.0.0/0"]
    egress_rules        = ["all-all"]
  }

  providers = {
    aws = provider.aws.this
  }
}

component "asg" {
  source = "../../modules/asg"

  inputs = {
    name                   = "wordpress-${var.environment}"
    subnet_ids             = var.public_subnets
    security_group_id      = component.web_sg.security_group_id
    db_endpoint            = var.db_endpoint
    db_password_secret_arn = var.db_password_secret_arn
  }

  providers = {
    aws = provider.aws.this
  }
}
