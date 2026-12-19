# Tests for class1_modules/modules/asg. No AWS account needed: the AWS provider is mocked.

mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }

  # The registry autoscaling module builds IAM policies with this data source.
  # Its fake answer must be valid JSON.
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name                   = "wordpress-test"
  subnet_ids             = ["subnet-1", "subnet-2", "subnet-3"]
  security_group_id      = "sg-123"
  db_endpoint            = "wordpress-test.abc123.us-east-1.rds.amazonaws.com"
  db_password_secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:rds!db-test"
}

run "server_reads_only_its_own_secret" {
  command = plan

  module {
    source = "../class1_modules/modules/asg"
  }

  assert {
    condition     = jsondecode(aws_iam_policy.read_db_password.policy).Statement[0].Resource == var.db_password_secret_arn
    error_message = "The web server may read only its own database password."
  }
}

run "boot_script_has_database_address" {
  command = plan

  module {
    source = "../class1_modules/modules/asg"
  }

  assert {
    condition     = strcontains(base64decode(local.user_data), "wordpress-test.abc123.us-east-1.rds.amazonaws.com")
    error_message = "The boot script must point WordPress at the database."
  }
}

run "ssh_is_off_by_default" {
  command = plan

  module {
    source = "../class1_modules/modules/asg"
  }

  assert {
    condition     = length(aws_key_pair.this) == 0 && length(aws_vpc_security_group_ingress_rule.ssh) == 0
    error_message = "Without a public key there must be no key pair and no port 22."
  }
}

run "ssh_only_from_allowed_address" {
  command = plan

  module {
    source = "../class1_modules/modules/asg"
  }

  variables {
    ssh_public_key   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyOnlyForTerraformTest student@laptop"
    ssh_allowed_cidr = "203.0.113.10/32"
  }

  assert {
    condition     = length(aws_key_pair.this) == 1
    error_message = "A public key must create one key pair."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.ssh[0].cidr_ipv4 == "203.0.113.10/32"
    error_message = "Port 22 must be open only for the allowed address."
  }
}

run "ssm_closes_port_22_and_adds_policy" {
  command = plan

  module {
    source = "../class1_modules/modules/asg"
  }

  variables {
    enable_ssm       = true
    ssh_public_key   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyOnlyForTerraformTest student@laptop"
    ssh_allowed_cidr = "203.0.113.10/32"
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ssh) == 0
    error_message = "With SSM on, port 22 must stay closed."
  }

  assert {
    condition     = local.iam_role_policies["ssm"] == "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    error_message = "With SSM on, the server's role needs AmazonSSMManagedInstanceCore."
  }
}

run "no_ssm_policy_by_default" {
  command = plan

  module {
    source = "../class1_modules/modules/asg"
  }

  assert {
    condition     = !contains(keys(local.iam_role_policies), "ssm")
    error_message = "SSM must be off unless enable_ssm is true."
  }
}
