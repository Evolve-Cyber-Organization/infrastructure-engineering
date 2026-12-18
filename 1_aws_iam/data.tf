# TLS cert of HCP Terraform's OIDC issuer, for the provider thumbprint
data "tls_certificate" "hcp" {
  url = "https://app.terraform.io"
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
