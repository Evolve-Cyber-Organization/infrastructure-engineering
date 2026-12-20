# Registers each module in your private registry as a TAG-BASED module that
# reads its folder from your fork. All three live in one repo, so each one sets:
#   - source_directory: the folder to publish
#   - tag_prefix:       the git tag prefix that releases ITS versions
#
# `terraform apply` runs ONCE to register them. After that you publish a new
# version by pushing a git tag — no more apply, no script:
#
#   git tag vpc-v1.0.0 && git push origin vpc-v1.0.0   # -> publishes vpc 1.0.0
#   git tag vpc-v1.1.0 && git push origin vpc-v1.1.0   # -> publishes vpc 1.1.0
#
# The registry auto-imports each matching tag. Versions are immutable: to change
# one, push the next semver tag.
resource "tfe_registry_module" "this" {
  for_each = var.modules

  organization    = var.organization
  name            = each.key
  module_provider = "aws"
  registry_name   = "private"

  vcs_repo {
    identifier                 = var.github_repo
    display_identifier         = var.github_repo
    github_app_installation_id = data.tfe_github_app_installation.github.id

    # Tag-based publishing: `tags = true` and NO branch. New versions come from
    # pushing git tags, so the registry tracks whatever tags you push.
    tags = true

    # Monorepo support (publish one module out of a shared repo).
    source_directory = each.value.source_directory
    tag_prefix       = each.value.tag_prefix
  }
}
