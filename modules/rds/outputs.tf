output "endpoint" {
  description = "Database host name"
  value       = aws_db_instance.this.address
}

output "password_secret_arn" {
  description = "Secrets Manager secret that holds the username and password"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
