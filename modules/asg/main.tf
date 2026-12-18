# Lets the web server read only its own database password
resource "aws_iam_policy" "read_db_password" {
  name = "${var.name}-read-db-password"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "secretsmanager:GetSecretValue"
      Resource = var.db_password_secret_arn
    }]
  })
}

module "asg" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "~> 9.0"

  name                = var.name
  min_size            = 1
  max_size            = 1
  desired_capacity    = 1
  vpc_zone_identifier = var.subnet_ids
  health_check_type   = "EC2"

  image_id        = data.aws_ami.al2023.id
  instance_type   = var.instance_type
  security_groups = [var.security_group_id]
  user_data       = local.user_data

  # Public IP so you can open WordPress in a browser (the VPC has no NAT gateway)
  network_interfaces = [{
    device_index                = 0
    associate_public_ip_address = true
  }]

  create_iam_instance_profile = true
  iam_role_name               = var.name
  iam_role_policies = {
    read_db_password = aws_iam_policy.read_db_password.arn
  }
}
