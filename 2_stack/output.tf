output "project_id" {
  value = tfe_project.this.id
}

output "stack_id" {
  value = tfe_stack.three_tier.id
}
