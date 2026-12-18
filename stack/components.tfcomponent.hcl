# Same three tiers as the vpc/rds/asg workspaces, but outputs flow directly
# between components instead of through terraform_remote_state + run triggers.

component "vpc" {
  source = "./modules/vpc"

  inputs = {
    name = "stack-${var.environment}"
    cidr = var.vpc_cidr
  }

  providers = {
    aws = provider.aws.this
  }
}

component "rds" {
  source = "./modules/rds"

  inputs = {
    name       = "stack-${var.environment}"
    subnet_ids = component.vpc.private_subnets
  }

  providers = {
    aws = provider.aws.this
  }
}

component "sg" {
  source = "./modules/sg"

  inputs = {
    name     = "stack-${var.environment}-app"
    vpc_id   = component.vpc.vpc_id
    vpc_cidr = var.vpc_cidr
  }

  providers = {
    aws = provider.aws.this
  }
}
