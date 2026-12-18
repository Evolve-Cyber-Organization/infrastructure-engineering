identity_token "aws" {
  audience = ["aws.workload.identity"]
}

locals {
  # Created by ../../1_aws_iam. Change the 12-digit number to your AWS account ID.
  role_arn = "arn:aws:iam::713287746880:role/hcp-terraform-wordpress"
}

# Read the VPC values that the infrastructure stack publishes.
# Format: app.terraform.io/<organization>/<project>/<stack>
upstream_input "infrastructure" {
  type   = "stack"
  source = "app.terraform.io/Sadykov/wordpress/infrastructure"
}

deployment "dev" {
  inputs = {
    environment     = "dev"
    region          = "us-east-1"
    vpc_id          = upstream_input.infrastructure.vpc["dev"].vpc_id
    vpc_cidr        = upstream_input.infrastructure.vpc["dev"].vpc_cidr
    private_subnets = upstream_input.infrastructure.vpc["dev"].private_subnets
    role_arn        = local.role_arn
    identity_token  = identity_token.aws.jwt
  }
}

deployment "qa" {
  inputs = {
    environment     = "qa"
    region          = "us-east-2"
    vpc_id          = upstream_input.infrastructure.vpc["qa"].vpc_id
    vpc_cidr        = upstream_input.infrastructure.vpc["qa"].vpc_cidr
    private_subnets = upstream_input.infrastructure.vpc["qa"].private_subnets
    role_arn        = local.role_arn
    identity_token  = identity_token.aws.jwt
  }
}

deployment "prod" {
  inputs = {
    environment     = "prod"
    region          = "us-west-2"
    vpc_id          = upstream_input.infrastructure.vpc["prod"].vpc_id
    vpc_cidr        = upstream_input.infrastructure.vpc["prod"].vpc_cidr
    private_subnets = upstream_input.infrastructure.vpc["prod"].private_subnets
    role_arn        = local.role_arn
    identity_token  = identity_token.aws.jwt
  }
}

# Share the database address with the application stack
publish_output "db" {
  description = "Database endpoint and password secret for each environment"
  value = {
    dev = {
      endpoint            = deployment.dev.db_endpoint
      password_secret_arn = deployment.dev.db_password_secret_arn
    }
    qa = {
      endpoint            = deployment.qa.db_endpoint
      password_secret_arn = deployment.qa.db_password_secret_arn
    }
    prod = {
      endpoint            = deployment.prod.db_endpoint
      password_secret_arn = deployment.prod.db_password_secret_arn
    }
  }
}
