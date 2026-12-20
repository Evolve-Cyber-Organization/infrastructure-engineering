#!/usr/bin/env bash
# setenv.sh — point Terraform at YOUR HCP org, YOUR state workspace, and YOUR
# fork, so everyone in the class runs the exact same commands and only this file
# differs. You do NOT edit any .tf file.
#
#   1. Edit the two values below.
#   2. Run it WITH `source` (so the exports stay in your shell):
#        source setenv.sh
#   3. Then: terraform login  →  terraform init  →  terraform apply

# Must be sourced, not executed, or the exports vanish when it exits.
(return 0 2>/dev/null) || { echo "Run me as:  source setenv.sh"; exit 1; }

# ── EDIT THESE TWO ───────────────────────────────────────────────────────────
HCP_ORG="your-hcp-org"                                         # your HCP Terraform org
GITHUB_FORK="your-github-username/infrastructure-engineering"  # your fork (owner/name)
# ─────────────────────────────────────────────────────────────────────────────

# State backend: the empty `cloud {}` block in terraform.tf reads these.
export TF_CLOUD_ORGANIZATION="$HCP_ORG"
export TF_WORKSPACE="class1-modules"

# Input variables for the publish config (variables.tf).
export TF_VAR_organization="$HCP_ORG"
export TF_VAR_github_repo="$GITHUB_FORK"

echo "Terraform env ready:"
echo "  state workspace : $TF_CLOUD_ORGANIZATION / $TF_WORKSPACE"
echo "  your fork       : $TF_VAR_github_repo"
echo
echo "Next:  terraform login  →  terraform init  →  terraform apply"
echo
echo "One-time: in HCP, set workspace '$TF_WORKSPACE' Execution Mode = Local"
echo "          (Settings → General). We run the tfe provider locally; HCP stores state."
