#!/usr/bin/env bash
# setenv.sh — point Terraform at YOUR HCP org (registry + remote state) and YOUR
# fork, so everyone in the class runs the exact same commands. It also CREATES
# your state workspace for you (Local execution) via the HCP API, so there's no
# HCP UI setup. You do NOT edit any .tf file and you do NOT type a pile of
# `export`s — this one line does it:
#
#        source setenv.sh <hcp-org>
#        source setenv.sh Sadykov
#
# Your fork is auto-detected from `git remote origin`. If that's wrong, pass it
# as a second argument:
#
#        source setenv.sh Sadykov farrukh90/infrastructure-engineering
#
# IMPORTANT: run `terraform login` BEFORE sourcing this (the script needs your
# login token to create the state workspace). You MUST use `source` (not
# ./setenv.sh), so the exports stay in your shell. Then: terraform init → apply.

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

# Remote-state backend (terraform.tf's `cloud {}` reads these) + publish inputs.
export TF_CLOUD_ORGANIZATION="$HCP_ORG"
export TF_WORKSPACE="class1-modules"
export TF_VAR_organization="$HCP_ORG"
export TF_VAR_github_repo="$GITHUB_FORK"

# ── Create the state workspace (Local execution) if it doesn't exist ──────────
# Uses your `terraform login` token; idempotent. If you're not logged in yet,
# it just tells you to log in and re-source — no harm done.
_tfe_host="app.terraform.io"
_cred="${HOME:-/root}/.terraform.d/credentials.tfrc.json"
_token=""
[ -f "$_cred" ] && _token="$(jq -r --arg h "$_tfe_host" '.credentials[$h].token // empty' "$_cred" 2>/dev/null)"

if [ -z "$_token" ]; then
  echo "⚠️  Not logged in to HCP yet — skipping state-workspace setup."
  echo "    Run:  terraform login   then re-run:  source setenv.sh $HCP_ORG"
else
  _api="https://$_tfe_host/api/v2"
  _ct="Content-Type: application/vnd.api+json"
  _code="$(curl -sS -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $_token" \
    "$_api/organizations/$HCP_ORG/workspaces/$TF_WORKSPACE" 2>/dev/null)"
  if [ "$_code" = "200" ]; then
    # Exists — make sure it's Local execution (idempotent).
    curl -sS -o /dev/null -H "Authorization: Bearer $_token" -H "$_ct" -X PATCH \
      "$_api/organizations/$HCP_ORG/workspaces/$TF_WORKSPACE" \
      -d '{"data":{"type":"workspaces","attributes":{"execution-mode":"local"}}}' 2>/dev/null
    echo "✓ State workspace '$TF_WORKSPACE' ready (Local execution)."
  elif [ "$_code" = "404" ]; then
    _new="$(curl -sS -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $_token" -H "$_ct" -X POST \
      "$_api/organizations/$HCP_ORG/workspaces" \
      -d "{\"data\":{\"type\":\"workspaces\",\"attributes\":{\"name\":\"$TF_WORKSPACE\",\"execution-mode\":\"local\"}}}" 2>/dev/null)"
    if [ "$_new" = "201" ]; then
      echo "✓ Created state workspace '$TF_WORKSPACE' (Local execution)."
    else
      echo "⚠️  Couldn't create workspace '$TF_WORKSPACE' (HTTP $_new)."
      echo "    Check the org name is exactly '$HCP_ORG' and that 'terraform login' worked."
    fi
  else
    echo "⚠️  Couldn't reach HCP to check the workspace (HTTP $_code)."
    echo "    Check the org name / your network, or create '$TF_WORKSPACE' in the HCP UI (Local execution)."
  fi
fi
unset _tfe_host _cred _token _api _ct _code _new

echo
echo "✓ Terraform env ready:"
echo "  HCP org / workspace : $TF_CLOUD_ORGANIZATION / $TF_WORKSPACE"
echo "  your fork           : $TF_VAR_github_repo"
echo
echo "Next:  terraform init  →  terraform apply"
