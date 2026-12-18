# Lets AWS trust tokens from HCP Terraform.
# Only ONE is allowed per AWS account. Class 6 (stacks) reuses this one.
resource "aws_iam_openid_connect_provider" "hcp" {
  url             = "https://app.terraform.io"
  client_id_list  = ["aws.workload.identity"]
  thumbprint_list = [data.tls_certificate.hcp.certificates[0].sha1_fingerprint]
}

# The role every workspace in the project uses to log in to AWS
resource "aws_iam_role" "workspaces" {
  name               = "hcp-terraform-${var.project}"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

# Broad managed policies for the class; tighten them for real environments
resource "aws_iam_role_policy_attachment" "workspaces" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonVPCFullAccess",
    "arn:aws:iam::aws:policy/AmazonRDSFullAccess",
    "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
  ])

  role       = aws_iam_role.workspaces.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "extra" {
  name   = "extra"
  role   = aws_iam_role.workspaces.id
  policy = data.aws_iam_policy_document.extra.json
}
