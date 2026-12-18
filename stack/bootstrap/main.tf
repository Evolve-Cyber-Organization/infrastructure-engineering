# Run once, locally, with your own AWS credentials:
#   cd stack/bootstrap && terraform init && terraform apply
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "organization" {
  type    = string
  default = "Sadykov"
}

variable "project" {
  type    = string
  default = "three-tier"
}

variable "stack" {
  type    = string
  default = "three-tier-stack"
}

data "tls_certificate" "hcp" {
  url = "https://app.terraform.io"
}

resource "aws_iam_openid_connect_provider" "hcp" {
  url             = "https://app.terraform.io"
  client_id_list  = ["aws.workload.identity"]
  thumbprint_list = [data.tls_certificate.hcp.certificates[0].sha1_fingerprint]
}

# Only this one stack (any deployment) in this org/project can assume the role
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.hcp.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "app.terraform.io:aud"
      values   = ["aws.workload.identity"]
    }

    condition {
      test     = "StringLike"
      variable = "app.terraform.io:sub"
      values   = ["organization:${var.organization}:project:${var.project}:stack:${var.stack}:*"]
    }
  }
}

resource "aws_iam_role" "stack" {
  name               = "hcp-terraform-${var.stack}"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

# Broad managed policies for the demo; tighten for real environments
resource "aws_iam_role_policy_attachment" "stack" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonVPCFullAccess",
    "arn:aws:iam::aws:policy/AmazonRDSFullAccess",
  ])

  role       = aws_iam_role.stack.name
  policy_arn = each.value
}

output "role_arn" {
  value = aws_iam_role.stack.arn
}
