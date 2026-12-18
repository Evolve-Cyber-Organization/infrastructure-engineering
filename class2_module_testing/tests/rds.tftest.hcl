# Tests for class1_modules/modules/rds. No AWS account needed: the AWS provider is mocked.

mock_provider "aws" {
  # RDS fills in the password secret after it creates the database. Fake it here.
  mock_resource "aws_db_instance" {
    defaults = {
      address            = "wordpress-test.abc123.us-east-1.rds.amazonaws.com"
      master_user_secret = [{ secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:rds!db-test" }]
    }
  }
}

variables {
  name              = "wordpress-test"
  subnet_ids        = ["subnet-1", "subnet-2", "subnet-3"]
  security_group_id = "sg-123"
}

run "database_is_private" {
  command = plan

  module {
    source = "../class1_modules/modules/rds"
  }

  assert {
    condition     = aws_db_instance.this.publicly_accessible == false
    error_message = "The database must not be reachable from the internet."
  }

  assert {
    condition     = aws_db_instance.this.storage_encrypted == true
    error_message = "The database disk must be encrypted."
  }
}

run "password_is_managed_by_aws" {
  command = plan

  module {
    source = "../class1_modules/modules/rds"
  }

  assert {
    condition     = aws_db_instance.this.manage_master_user_password == true
    error_message = "RDS must create the password and keep it in Secrets Manager."
  }
}

run "outputs_endpoint_and_secret" {
  command = apply

  module {
    source = "../class1_modules/modules/rds"
  }

  assert {
    condition     = output.endpoint == "wordpress-test.abc123.us-east-1.rds.amazonaws.com"
    error_message = "The module must output the database address."
  }

  assert {
    condition     = startswith(output.password_secret_arn, "arn:aws:secretsmanager:")
    error_message = "The module must output the password secret ARN."
  }
}

run "instance_class_can_change" {
  command = plan

  module {
    source = "../class1_modules/modules/rds"
  }

  variables {
    instance_class = "db.t4g.small"
  }

  assert {
    condition     = aws_db_instance.this.instance_class == "db.t4g.small"
    error_message = "instance_class must be passed to the database."
  }
}
