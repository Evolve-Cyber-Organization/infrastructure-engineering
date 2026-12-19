# Tests for class1_modules/modules/vpc. No AWS account needed: the AWS provider is mocked.

mock_provider "aws" {
  # Fake answer for the availability-zone lookup in modules/vpc/data.tf
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d"]
    }
  }
}

variables {
  name = "test"
  cidr = "10.10.0.0/16"
}

run "creates_three_private_subnets" {
  command = apply

  module {
    source = "../class1_modules/modules/vpc"
  }

  assert {
    condition     = length(output.private_subnet_cidrs) == 3
    error_message = "The VPC must have 3 private subnets."
  }

  assert {
    condition     = output.private_subnet_cidrs[0] == "10.10.1.0/24"
    error_message = "The first private subnet must be 10.10.1.0/24."
  }
}

run "creates_three_public_subnets" {
  command = apply

  module {
    source = "../class1_modules/modules/vpc"
  }

  assert {
    condition     = output.public_subnet_cidrs == ["10.10.101.0/24", "10.10.102.0/24", "10.10.103.0/24"]
    error_message = "Public subnets must be 10.10.101-103.0/24."
  }
}

run "subnets_follow_the_cidr" {
  command = apply

  module {
    source = "../class1_modules/modules/vpc"
  }

  variables {
    cidr = "10.30.0.0/16"
  }

  assert {
    condition     = output.private_subnet_cidrs[0] == "10.30.1.0/24"
    error_message = "Subnets must be carved out of the VPC CIDR."
  }
}

run "no_nat_gateway_by_default" {
  command = apply

  module {
    source = "../class1_modules/modules/vpc"
  }

  assert {
    condition     = length(output.nat_public_ips) == 0
    error_message = "A NAT gateway costs money. It must be off unless enable_nat is true."
  }
}

run "enable_nat_creates_one_nat_gateway" {
  command = apply

  module {
    source = "../class1_modules/modules/vpc"
  }

  variables {
    enable_nat = true
  }

  assert {
    condition     = length(output.nat_public_ips) == 1
    error_message = "enable_nat must create exactly one NAT gateway for the whole VPC."
  }
}
