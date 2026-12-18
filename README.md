# terraform-cloud-demo2

- `stack/`: the three-tier infrastructure as an HCP Terraform Stack. Modules live in
  `stack/modules/`; `stack/bootstrap/` creates the AWS OIDC role.
- `workspaces/`: creates the `three-tier` TFC project and the stack itself.
