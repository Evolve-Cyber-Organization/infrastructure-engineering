# The registry address of each module — use these in a `source =` line.
output "module_sources" {
  description = "Use as the `source` of a module block."
  value = {
    for name, m in tfe_registry_module.this :
    name => "app.terraform.io/${var.organization}/${name}/aws"
  }
}

# The exact command to release each module's first version.
output "release_v1_0_0" {
  description = "Run one of these (then push) to publish v1.0.0 of a module."
  value = {
    for name, m in var.modules :
    name => "git tag ${m.tag_prefix}v1.0.0 && git push origin ${m.tag_prefix}v1.0.0"
  }
}
