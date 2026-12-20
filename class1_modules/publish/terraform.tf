terraform {
  # State lives in an HCP Terraform workspace (not on your laptop). The org and
  # workspace name come from the ENVIRONMENT — TF_CLOUD_ORGANIZATION and
  # TF_WORKSPACE — which `setenv.sh` sets for you, so you don't edit this file.
  #
  # IMPORTANT: set this workspace's Execution Mode to **Local** in the HCP UI
  # (Workspace → Settings → General → Execution Mode → Local). We run the `tfe`
  # provider with your `terraform login` token on your own machine; HCP just
  # holds the state. (With the default "Remote" mode the run happens inside HCP,
  # where that token isn't present, and it fails.)
  cloud {}

  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.84"
    }
  }
}
