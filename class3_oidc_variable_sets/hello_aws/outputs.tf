output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

# Shows the role HCP Terraform logged in as
output "logged_in_as" {
  value = data.aws_caller_identity.current.arn
}
