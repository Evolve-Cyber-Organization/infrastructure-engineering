required_providers {
  aws = {
    source  = "hashicorp/aws"
    version = "~> 6.0"
  }
}

# One AWS provider per deployment, authenticated with HCP Terraform's OIDC token
# (no static AWS keys). The role is created by ../1_aws_iam.
provider "aws" "this" {
  config {
    region = var.region

    assume_role_with_web_identity {
      role_arn           = var.role_arn
      web_identity_token = var.identity_token
    }

    default_tags {
      tags = {
        Terraform   = "true"
        Environment = var.environment
        ManagedBy   = "DevOps"
        TriggeredBy = "stack"
      }
    }
  }
}
