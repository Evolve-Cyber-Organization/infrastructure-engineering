required_providers {
  aws = {
    source  = "hashicorp/aws"
    version = "~> 6.0"
  }
}

# One AWS provider per deployment. It logs in with HCP Terraform's OIDC token
# and the IAM role created by ../../1_aws_iam (no saved AWS keys).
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
        Stack       = "infrastructure"
        ManagedBy   = "DevOps"
      }
    }
  }
}
