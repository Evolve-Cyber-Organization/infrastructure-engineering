# Read the outputs of the infrastructure-dev workspace
data "terraform_remote_state" "infrastructure" {
  backend = "remote"

  config = {
    organization = "Sadykov"
    workspaces = {
      name = "infrastructure-${var.environment}"
    }
  }
}
