output "project_id" {
  value = tfe_project.this.id
}

output "workspace_ids" {
  value = { for k, ws in tfe_workspace.this : k => ws.id }
}

output "workspace_urls" {
  value = { for k, ws in tfe_workspace.this : k => ws.html_url }
}

output "stack_id" {
  value = tfe_stack.three_tier.id
}
