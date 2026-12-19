# TLS certificate of HCP Terraform, for the OIDC provider thumbprint
data "tls_certificate" "hcp" {
  url = "https://app.terraform.io"
}

data "aws_caller_identity" "current" {}

# Who may use the role: any workspace in this organization and project, in plan or apply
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
      values   = ["organization:${var.organization}:project:${var.project}:workspace:*:run_phase:*"]
    }
  }
}

# Extra permissions the WordPress code needs besides the managed policies in main.tf
data "aws_iam_policy_document" "extra" {
  # The application creates an IAM role for the web server. Only names that start with "wordpress-".
  statement {
    actions = [
      "iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:TagRole", "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy", "iam:ListRolePolicies", "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole", "iam:AttachRolePolicy", "iam:DetachRolePolicy",
      "iam:PassRole",
      "iam:CreateInstanceProfile", "iam:DeleteInstanceProfile", "iam:GetInstanceProfile",
      "iam:TagInstanceProfile", "iam:AddRoleToInstanceProfile", "iam:RemoveRoleFromInstanceProfile",
      "iam:CreatePolicy", "iam:DeletePolicy", "iam:GetPolicy", "iam:GetPolicyVersion",
      "iam:ListPolicyVersions", "iam:CreatePolicyVersion", "iam:DeletePolicyVersion", "iam:TagPolicy",
    ]
    resources = [
      "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/wordpress-*",
      "arn:aws:iam::${data.aws_caller_identity.current.account_id}:instance-profile/wordpress-*",
      "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/wordpress-*",
    ]
  }

  # RDS keeps the database password in Secrets Manager
  statement {
    actions = [
      "secretsmanager:CreateSecret", "secretsmanager:DeleteSecret", "secretsmanager:DescribeSecret",
      "secretsmanager:RotateSecret", "secretsmanager:TagResource", "secretsmanager:UntagResource",
    ]
    resources = ["arn:aws:secretsmanager:*:${data.aws_caller_identity.current.account_id}:secret:rds!*"]
  }

  statement {
    actions   = ["kms:DescribeKey", "kms:CreateGrant", "kms:Decrypt", "kms:GenerateDataKey"]
    resources = ["*"]
  }

  # Class 7 saves one SSM parameter per environment, only under /pr-demo/
  statement {
    actions = [
      "ssm:PutParameter", "ssm:GetParameter", "ssm:GetParameters", "ssm:DeleteParameter",
      "ssm:AddTagsToResource", "ssm:RemoveTagsFromResource", "ssm:ListTagsForResource",
    ]
    resources = ["arn:aws:ssm:*:${data.aws_caller_identity.current.account_id}:parameter/pr-demo/*"]
  }

  statement {
    actions   = ["ssm:DescribeParameters"]
    resources = ["*"]
  }
}
