output "db_endpoint" {
  value = module.rds.endpoint
}

output "db_password_secret_arn" {
  value = module.rds.password_secret_arn
}
