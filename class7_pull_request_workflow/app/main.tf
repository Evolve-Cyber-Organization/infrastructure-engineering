# One free SSM parameter. Small on purpose: this class is about the workflow, not the resource.
resource "aws_ssm_parameter" "message" {
  name  = local.parameter_name
  type  = "String"
  value = var.message
}
