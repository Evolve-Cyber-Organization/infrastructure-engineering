identity_token "aws" {
  audience = ["aws.workload.identity"]
}

locals {
  # Created by ../../1_aws_iam. Change the 12-digit number to your AWS account ID.
  role_arn = "arn:aws:iam::713287746880:role/hcp-terraform-wordpress"
}

deployment "dev" {
  inputs = {
    environment    = "dev"
    region         = "us-east-1"
    vpc_cidr       = "10.10.0.0/16"
    enable_nat     = false # true: servers can live in private subnets (~$0.045/hour)
    role_arn       = local.role_arn
    identity_token = identity_token.aws.jwt
  }
}

deployment "qa" {
  inputs = {
    environment    = "qa"
    region         = "us-east-2"
    vpc_cidr       = "10.20.0.0/16"
    enable_nat     = false # true: servers can live in private subnets (~$0.045/hour)
    role_arn       = local.role_arn
    identity_token = identity_token.aws.jwt
  }
}

deployment "prod" {
  inputs = {
    environment    = "prod"
    region         = "us-west-2"
    vpc_cidr       = "10.30.0.0/16"
    enable_nat     = false # true: servers can live in private subnets (~$0.045/hour)
    role_arn       = local.role_arn
    identity_token = identity_token.aws.jwt
  }
}

# Share the VPC values with the database and application stacks (linked stacks).
# Other stacks read them as upstream_input.infrastructure.vpc["dev"].vpc_id, and so on.
publish_output "vpc" {
  description = "VPC ID, CIDR and subnets for each environment"
  value = {
    dev = {
      vpc_id          = deployment.dev.vpc_id
      vpc_cidr        = deployment.dev.vpc_cidr
      private_subnets = deployment.dev.private_subnets
      public_subnets  = deployment.dev.public_subnets
    }
    qa = {
      vpc_id          = deployment.qa.vpc_id
      vpc_cidr        = deployment.qa.vpc_cidr
      private_subnets = deployment.qa.private_subnets
      public_subnets  = deployment.qa.public_subnets
    }
    prod = {
      vpc_id          = deployment.prod.vpc_id
      vpc_cidr        = deployment.prod.vpc_cidr
      private_subnets = deployment.prod.private_subnets
      public_subnets  = deployment.prod.public_subnets
    }
  }
}
