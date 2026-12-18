# Authenticates with TFE_TOKEN env var or `terraform login` credentials
provider "tfe" {
  organization = var.organization
}
