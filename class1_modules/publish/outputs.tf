# Copy these into the `source` of a module block
output "module_sources" {
  value = {
    for name, m in tfe_registry_module.this :
    name => "app.terraform.io/${var.organization}/${name}/aws"
  }
}
