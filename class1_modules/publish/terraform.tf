terraform {
  # Remote state in HCP Terraform. The org and workspace come from the
  # ENVIRONMENT — TF_CLOUD_ORGANIZATION and TF_WORKSPACE — which `setenv.sh`
  # sets for you, so you never edit this file.
  #
  # You don't create the workspace by hand either: `setenv.sh` creates it (as
  # **Local execution**) via the HCP API if it doesn't exist. Local execution is
  # required because the `tfe` provider runs with your `terraform login` token on
  # THIS machine; HCP only stores the state. (With the default "Remote" mode the
  # run happens inside HCP, where that token isn't present, and it fails.)
  cloud {}

  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.84"
    }
  }
}
