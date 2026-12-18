output "role_arn" {
  description = "Role the workspaces use. 2_variable_set reads this."
  value       = aws_iam_role.workspaces.arn
}

output "oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.hcp.arn
}
