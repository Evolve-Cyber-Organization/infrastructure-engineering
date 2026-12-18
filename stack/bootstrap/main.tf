resource "aws_iam_openid_connect_provider" "hcp" {
  url             = "https://app.terraform.io"
  client_id_list  = ["aws.workload.identity"]
  thumbprint_list = [data.tls_certificate.hcp.certificates[0].sha1_fingerprint]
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
