#!/usr/bin/env bash
# setenv.sh — point Terraform at YOUR HCP org, YOUR state workspace, and YOUR
# fork, so everyone in the class runs the exact same commands. You do NOT edit
# any .tf file, and you do NOT type a pile of `export`s — this one line does it:
#
#        source setenv.sh <hcp-org>
#        source setenv.sh Sadykov
#
# Your fork is auto-detected from `git remote origin`. If that's wrong (or you
# want to be explicit), pass it as a second argument:
#
#        source setenv.sh <hcp-org> <owner/repo>
#        source setenv.sh Sadykov farrukh90/infrastructure-engineering
#
# You MUST use `source` (not ./setenv.sh), so the exports stay in your shell.
# Then: terraform login  →  terraform init  →  terraform apply

# Must be sourced, not executed, or the exports vanish when it exits.
(return 0 2>/dev/null) || { echo "Run me as:  source setenv.sh <hcp-org>"; exit 1; }

# 1) HCP org: first argument (or edit the default here).
HCP_ORG="${1:-your-hcp-org}"

# 2) Fork: second argument, else auto-detected from the origin remote.
if [ -n "$2" ]; then
  GITHUB_FORK="$2"
else
  GITHUB_FORK="$(git config --get remote.origin.url 2>/dev/null \
    | sed -E 's#^git@github.com:##; s#^https://github.com/##; s#\.git$##')"
fi

# Guard: we need a real org before Terraform can talk to HCP.
if [ -z "$HCP_ORG" ] || [ "$HCP_ORG" = "your-hcp-org" ]; then
  echo "✗ No HCP org given. Run:  source setenv.sh <your-hcp-org>"
  echo "    e.g.  source setenv.sh Sadykov"
  return 1
fi
if [ -z "$GITHUB_FORK" ]; then
  echo "✗ Could not detect your fork from git. Pass it explicitly:"
  echo "    source setenv.sh $HCP_ORG <owner/repo>"
  return 1
fi

# State backend: the empty `cloud {}` block in terraform.tf reads these.
export TF_CLOUD_ORGANIZATION="$HCP_ORG"
export TF_WORKSPACE="class1-modules"

# Input variables for the publish config (variables.tf).
export TF_VAR_organization="$HCP_ORG"
export TF_VAR_github_repo="$GITHUB_FORK"

echo "✓ Terraform env ready:"
echo "  HCP org / workspace : $TF_CLOUD_ORGANIZATION / $TF_WORKSPACE"
echo "  your fork           : $TF_VAR_github_repo"
echo
echo "Next:  terraform login  →  terraform init  →  terraform apply"
echo
echo "One-time: in HCP, set workspace '$TF_WORKSPACE' Execution Mode = Local"
echo "          (Settings → General). We run the tfe provider locally; HCP stores state."
