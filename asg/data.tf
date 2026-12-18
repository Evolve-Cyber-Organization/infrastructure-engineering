# Read subnet info from another workspace
data "terraform_remote_state" "vpc" {
  backend = "remote"
  config = {
    organization = "Sadykov"
    workspaces = {
      name = "vpc"
    }
  }
}


# Read DB info from another workspace
data "terraform_remote_state" "rds" {
  backend = "remote"
  config = {
    organization = "Sadykov"
    workspaces = {
      name = "rds"
    }
  }
}
