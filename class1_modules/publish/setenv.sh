#!/usr/bin/env bash
# setenv.sh — point Terraform at YOUR HCP org, YOUR state workspace, and YOUR
# fork, so everyone in the class runs the exact same commands and only this file
# differs. You do NOT edit any .tf file.
#
# Give your org and fork ONE of two ways:
#   A) Pass them as arguments (nothing to edit):
#        source setenv.sh <hcp-org> <owner/repo>
#        source setenv.sh Sadykov farrukh90/infrastructure-engineering
#   B) Edit the two defaults below, then just:  source setenv.sh
#
# Either way you MUST use `source` (not ./setenv.sh), so the exports stay in
# your shell. Then: terraform login  →  terraform init  →  terraform apply

# Must be sourced, not executed, or the exports vanish when it exits.
(return 0 2>/dev/null) || { echo "Run me as:  source setenv.sh <hcp-org> <owner/repo>"; exit 1; }

# Values come from the command line if given, otherwise from these defaults.
# ── EDIT THESE (or pass them as `source setenv.sh <org> <owner/repo>`) ────────
HCP_ORG="${1:-your-hcp-org}"                                         # your HCP Terraform org
GITHUB_FORK="${2:-your-github-username/infrastructure-engineering}"  # your fork (owner/name)
# ─────────────────────────────────────────────────────────────────────────────

# State backend: the empty `cloud {}` block in terraform.tf reads these.
export TF_CLOUD_ORGANIZATION="$HCP_ORG"
export TF_WORKSPACE="class1-modules"

# Input variables for the publish config (variables.tf).
export TF_VAR_organization="$HCP_ORG"
export TF_VAR_github_repo="$GITHUB_FORK"

# Warn if the placeholders are still in place (neither edited nor passed as args).
case "$HCP_ORG/$GITHUB_FORK" in
  your-hcp-org/* | */your-github-username/*)
    echo "⚠️  Still using placeholders. Pass them in, e.g.:"
    echo "    source setenv.sh Sadykov farrukh90/infrastructure-engineering"
    echo ;;
esac

echo "Terraform env ready:"
echo "  state workspace : $TF_CLOUD_ORGANIZATION / $TF_WORKSPACE"
echo "  your fork       : $TF_VAR_github_repo"
echo
echo "Next:  terraform login  →  terraform init  →  terraform apply"
echo
echo "One-time: in HCP, set workspace '$TF_WORKSPACE' Execution Mode = Local"
echo "          (Settings → General). We run the tfe provider locally; HCP stores state."
