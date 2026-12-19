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

# Read the SSH public key and allowed address from the "ssh" variable set (class 3)
store "varset" "ssh" {
  name     = "ssh"
  category = "terraform"
}

# Read the database address that the database stack publishes
upstream_input "database" {
  type   = "stack"
  source = "app.terraform.io/Sadykov/wordpress/database"
}

deployment "dev" {
  inputs = {
    environment            = "dev"
    region                 = "us-east-1"
    vpc_id                 = upstream_input.infrastructure.vpc["dev"].vpc_id
    public_subnets         = upstream_input.infrastructure.vpc["dev"].public_subnets
    private_subnets        = upstream_input.infrastructure.vpc["dev"].private_subnets
    db_endpoint            = upstream_input.database.db["dev"].endpoint
    db_password_secret_arn = upstream_input.database.db["dev"].password_secret_arn
    ssh_public_key         = store.varset.ssh.ssh_public_key
    ssh_allowed_cidr       = store.varset.ssh.ssh_allowed_cidr
    private_servers        = false # true needs enable_nat = true in the infrastructure stack
    enable_ssm             = false
    role_arn               = local.role_arn
    identity_token         = identity_token.aws.jwt
  }
}

deployment "qa" {
  inputs = {
    environment            = "qa"
    region                 = "us-east-2"
    vpc_id                 = upstream_input.infrastructure.vpc["qa"].vpc_id
    public_subnets         = upstream_input.infrastructure.vpc["qa"].public_subnets
    private_subnets        = upstream_input.infrastructure.vpc["qa"].private_subnets
    db_endpoint            = upstream_input.database.db["qa"].endpoint
    db_password_secret_arn = upstream_input.database.db["qa"].password_secret_arn
    ssh_public_key         = store.varset.ssh.ssh_public_key
    ssh_allowed_cidr       = store.varset.ssh.ssh_allowed_cidr
    private_servers        = false # true needs enable_nat = true in the infrastructure stack
    enable_ssm             = false
    role_arn               = local.role_arn
    identity_token         = identity_token.aws.jwt
  }
}

deployment "prod" {
  inputs = {
    environment            = "prod"
    region                 = "us-west-2"
    vpc_id                 = upstream_input.infrastructure.vpc["prod"].vpc_id
    public_subnets         = upstream_input.infrastructure.vpc["prod"].public_subnets
    private_subnets        = upstream_input.infrastructure.vpc["prod"].private_subnets
    db_endpoint            = upstream_input.database.db["prod"].endpoint
    db_password_secret_arn = upstream_input.database.db["prod"].password_secret_arn
    ssh_public_key         = store.varset.ssh.ssh_public_key
    ssh_allowed_cidr       = store.varset.ssh.ssh_allowed_cidr
    private_servers        = false # true needs enable_nat = true in the infrastructure stack
    enable_ssm             = false
    role_arn               = local.role_arn
    identity_token         = identity_token.aws.jwt
  }
}
