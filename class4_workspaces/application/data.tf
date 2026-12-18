# Read the outputs of the infrastructure-dev and database-dev workspaces
data "terraform_remote_state" "infrastructure" {
  backend = "remote"

  config = {
    organization = "Sadykov"
    workspaces = {
      name = "infrastructure-${var.environment}"
    }
  }
}

data "terraform_remote_state" "database" {
  backend = "remote"

  config = {
    organization = "Sadykov"
    workspaces = {
      name = "database-${var.environment}"
    }
  }
}
