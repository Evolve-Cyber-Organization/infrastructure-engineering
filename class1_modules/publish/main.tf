# Publishes each module to your organization's private registry.
# All modules live in one repo, so each one says which folder to read (source_directory).
resource "tfe_registry_module" "this" {
  for_each = var.modules

  organization    = var.organization
  name            = each.key
  module_provider = "aws"

  # Branch-based publishing: the FIRST version is read from the main branch.
  # initial_version only applies when the module is first CREATED — it does not
  # publish later versions. New versions are published by the resource below.
  initial_version = each.value.version

  vcs_repo {
    display_identifier         = var.github_repo
    identifier                 = var.github_repo
    github_app_installation_id = data.tfe_github_app_installation.github.id
    branch                     = "main"
    source_directory           = each.value.source_directory
  }
}

# Publish a NEW version of a module whenever its `version` changes.
# The tfe provider can only set a module's initial_version, so additional
# versions are published through the HCP Terraform API (publish_version.sh).
# This is a SEPARATE instance per module (for_each), and triggers_replace is
# tied to that module's version — so bumping one module's version re-runs ONLY
# its instance; the other modules are left completely untouched.
# Idempotent: publishing a version that already exists is skipped, so the first
# apply (versions still at their initial value) does nothing here.
resource "terraform_data" "publish_version" {
  for_each = var.modules

  triggers_replace = each.value.version

  provisioner "local-exec" {
    command     = "${path.module}/publish_version.sh"
    interpreter = ["bash"]
    environment = {
      ORG     = var.organization
      NAME    = each.key
      VERSION = each.value.version
    }
  }

  depends_on = [tfe_registry_module.this]
}
