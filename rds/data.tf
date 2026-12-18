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
