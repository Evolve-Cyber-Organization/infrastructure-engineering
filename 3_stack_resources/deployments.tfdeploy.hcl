identity_token "aws" {
  audience = ["aws.workload.identity"]
}

locals {
  # Created by ../1_aws_iam
  role_arn = "arn:aws:iam::713287746880:role/hcp-terraform-three-tier-stack"
}

deployment "dev" {
  inputs = {
    environment    = "dev"
    region         = "us-east-1"
    vpc_cidr       = "10.10.0.0/16"
    role_arn       = local.role_arn
    identity_token = identity_token.aws.jwt
  }
}

deployment "prod" {
  inputs = {
    environment    = "prod"
    region         = "us-east-2"
    vpc_cidr       = "10.20.0.0/16"
    role_arn       = local.role_arn
    identity_token = identity_token.aws.jwt
  }
}
