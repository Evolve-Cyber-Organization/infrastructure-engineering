output "workspace_urls" {
  value = { for name, ws in tfe_workspace.this : name => ws.html_url }
}
