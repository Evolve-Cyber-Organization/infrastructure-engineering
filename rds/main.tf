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


# Create subnet group from above info
resource "aws_db_subnet_group" "terraform-cloud-demo" {
  name       = "terraform-cloud-demo"
  subnet_ids = [
    data.terraform_remote_state.vpc.outputs.private_subnets
  ]
}
