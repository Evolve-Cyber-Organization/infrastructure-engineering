terraform {
  # State is LOCAL (a terraform.tfstate file in this folder). We don't use an
  # HCP workspace for state here — that would mean creating a workspace and
  # flipping it to Local execution before you could do anything. Registering
  # modules doesn't need remote state, so we keep setup to zero.
  #
  # The `tfe` provider still talks to your HCP org (that's where the registry
  # lives); it authenticates with your `terraform login` token — no backend
  # needed. Because state is local it lives only on this lab pod: if the pod is
  # recycled and you re-run `apply`, see the README troubleshooting for the
  # one-liner that handles "module already exists".

  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.84"
    }
  }
}
