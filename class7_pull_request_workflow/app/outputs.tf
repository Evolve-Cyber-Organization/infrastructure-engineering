output "parameter_name" {
  value = aws_ssm_parameter.message.name
}

output "message" {
  value = aws_ssm_parameter.message.value
}
