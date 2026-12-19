# No keys here. HCP Terraform logs in with the aws-oidc variable set (class 3).
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Class       = "pull-request-workflow"
    }
  }
}
