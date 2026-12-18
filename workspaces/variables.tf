variable "organization" {
  description = "Terraform Cloud organization"
  type        = string
  default     = "Sadykov"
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

variable "oauth_token_id" {
  description = "TFC VCS OAuth token ID (Settings > Version Control > Providers, starts with ot-)"
  type        = string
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
