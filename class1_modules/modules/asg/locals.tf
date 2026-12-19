locals {
  # SSH is on only when a public key is given
  ssh_enabled = var.ssh_public_key != null

  # Port 22 opens only for SSH without SSM. With SSM, nothing connects in.
  open_port_22 = local.ssh_enabled && var.ssh_allowed_cidr != null && !var.enable_ssm

  # Policies on the web server's IAM role. SSM needs the AWS managed policy below.
  iam_role_policies = merge(
    { read_db_password = aws_iam_policy.read_db_password.arn },
    var.enable_ssm ? { ssm = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" } : {},
  )

  # Boot script that installs WordPress and connects it to the database
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    region    = data.aws_region.current.region
    db_host   = var.db_endpoint
    db_secret = var.db_password_secret_arn
  }))
}
