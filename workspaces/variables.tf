variable "organization" {
  description = "Terraform Cloud organization"
  type        = string
  default     = "Sadykov"
}

variable "project_name" {
  description = "Terraform Cloud project the workspaces are grouped under"
  type        = string
  default     = "three-tier"
}

variable "github_repo" {
  description = "GitHub repo (owner/name) the workspaces pull code from"
  type        = string
  default     = "farrukh90/terraform-cloud-demo2"
}

variable "branch" {
  description = "Branch the workspaces track"
  type        = string
  default     = "main"
}

variable "github_app_installation_id" {
  description = "Terraform Cloud GitHub App installation ID for the repo owner's account (starts with ghain-)"
  type        = string
  default     = "ghain-kKqoNNpkfhaDj1My" # farrukh90
}

# Workspace name => working directory in the repo, plus upstream workspaces
# that should trigger a run (the "chain": vpc -> rds -> asg)
variable "workspaces" {
  description = "Workspaces to create"
  type = map(object({
    working_directory = string
    triggered_by      = list(string)
  }))
  default = {
    vpc = {
      working_directory = "vpc"
      triggered_by      = []
    }
    rds = {
      working_directory = "rds"
      triggered_by      = ["vpc"]
    }
    asg = {
      working_directory = "asg"
      triggered_by      = ["vpc", "rds"]
    }
  }
}
