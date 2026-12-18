output "db_endpoint" {
  type  = string
  value = component.rds.endpoint
}

output "db_password_secret_arn" {
  type  = string
  value = component.rds.password_secret_arn
}
