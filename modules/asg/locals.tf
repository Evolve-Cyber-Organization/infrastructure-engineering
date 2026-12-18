locals {
  # Boot script that installs WordPress and connects it to the database
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    region    = data.aws_region.current.region
    db_host   = var.db_endpoint
    db_secret = var.db_password_secret_arn
  }))
}
