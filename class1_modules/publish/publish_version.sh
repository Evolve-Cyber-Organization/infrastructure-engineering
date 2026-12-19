#!/usr/bin/env bash
# Publish a new version of a PRIVATE registry module via the HCP Terraform API.
#
# Terraform's tfe provider can only set a module's *initial* version, so this
# script publishes every version after the first. It is called by the
# `terraform_data.publish_version` resource in main.tf, which passes:
#   ORG     - HCP Terraform organization (and private-registry namespace)
#   NAME    - module name (vpc / rds / asg)
#   VERSION - the semver version to publish
#
# For a branch-based module, POSTing a version makes HCP ingest the configured
# branch (main) at HEAD as that version. Idempotent: if the version already
# exists, it is skipped so re-applies never fail.
set -euo pipefail

: "${ORG:?ORG is required}"
: "${NAME:?NAME is required}"
: "${VERSION:?VERSION is required}"

# Token: prefer $TFE_TOKEN, else fall back to the `terraform login` credentials file.
TOKEN="${TFE_TOKEN:-}"
if [ -z "$TOKEN" ] && [ -f "$HOME/.terraform.d/credentials.tfrc.json" ]; then
  TOKEN=$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(next(iter(d["credentials"].values()))["token"])' \
    "$HOME/.terraform.d/credentials.tfrc.json" 2>/dev/null || true)
fi
if [ -z "$TOKEN" ]; then
  echo "ERROR: no HCP Terraform token found. Set TFE_TOKEN or run 'terraform login'." >&2
  exit 1
fi

api="https://app.terraform.io/api/v2/organizations/${ORG}/registry-modules/private/${ORG}/${NAME}/aws/versions"
body="{\"data\":{\"type\":\"registry-module-versions\",\"attributes\":{\"version\":\"${VERSION}\"}}}"

echo "Publishing ${NAME} v${VERSION} to the ${ORG} private registry..."
resp="$(mktemp)"
code=$(curl -sS -o "$resp" -w '%{http_code}' \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/vnd.api+json" \
  -X POST "$api" -d "$body" || true)

case "$code" in
  200|201)
    echo "  OK - ${NAME} v${VERSION} published; HCP is ingesting it from the main branch." ;;
  422)
    if grep -qiE "already|taken|exists|not unique" "$resp"; then
      echo "  SKIP - ${NAME} v${VERSION} already exists."
    else
      echo "  FAILED (422):" >&2; cat "$resp" >&2; echo >&2; rm -f "$resp"; exit 1
    fi ;;
  *)
    echo "  FAILED (HTTP ${code}):" >&2; cat "$resp" >&2; echo >&2; rm -f "$resp"; exit 1 ;;
esac
rm -f "$resp"
