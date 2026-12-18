output "project_id" {
  value = tfe_project.this.id
}

output "stack_ids" {
  value = { for name, stack in tfe_stack.this : name => stack.id }
}
