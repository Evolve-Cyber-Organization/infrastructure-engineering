output "project_id" {
  value = tfe_project.workspaces.id
}

output "hello_aws_url" {
  value = tfe_workspace.hello_aws.html_url
}

output "ssh_private_key_file" {
  value = local_sensitive_file.ssh_private_key.filename
}

output "ssh_allowed_cidr" {
  value = local.my_ip_cidr
}
