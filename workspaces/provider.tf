terraform {
  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.60"
    }
  }
}

# Authenticates with TFE_TOKEN env var or `terraform login` credentials
provider "tfe" {
  organization = var.organization
}
