# Publishes each module to your organization's private registry.
# All modules live in one repo, so each one says which folder to read (source_directory).
resource "tfe_registry_module" "this" {
  for_each = var.modules

  organization    = var.organization
  name            = each.key
  module_provider = "aws"

  # Branch-based publishing: the first version is 1.0.0, read from the main branch
  initial_version = "1.0.0"

  vcs_repo {
    display_identifier         = var.github_repo
    identifier                 = var.github_repo
    github_app_installation_id = data.tfe_github_app_installation.github.id
    branch                     = "main"
    source_directory           = each.value
  }
}
