#!/usr/bin/env bash
set -euo pipefail
umask 077
export TF_IN_AUTOMATION=1 TF_INPUT=0 CHECKPOINT_DISABLE=1
# Always plan from an empty local state without Google credentials.
export TF_VAR_GOOGLE_PROJECT=np-infracost-lab GOOGLE_OAUTH_ACCESS_TOKEN=plan-only-not-a-credential
tf="$PWD/.tools/terraform"
tmp=$(mktemp -d "$PWD/.state/plans.XXXXXX")
trap 'rm -r -- "$tmp"' EXIT
mkdir "$tmp/base" "$tmp/head"
if [[ -n ${BASE_DIR:-} ]]; then
  cp "$BASE_DIR"/*.tf "$BASE_DIR/.terraform.lock.hcl" "$tmp/base/"
else
  git archive main -- '*.tf' .terraform.lock.hcl | tar -xf - -C "$tmp/base"
fi
cp ./*.tf .terraform.lock.hcl "$tmp/head/"
for side in base head; do
  echo "Checking $side"
  dir="$tmp/$side"
  "$tf" -chdir="$dir" fmt -check
  "$tf" -chdir="$dir" init -no-color -backend=false -lockfile=readonly
  "$tf" -chdir="$dir" validate -no-color
  "$tf" -chdir="$dir" plan -input=false -refresh=false -no-color -out=local.tfplan >"$dir/plan.txt"
  grep '^Plan:' "$dir/plan.txt"
  "$tf" -chdir="$dir" show -json local.tfplan >".state/$side.json"
  jq -e '[.resource_changes[] | select(.mode=="managed") | .change.actions] == [["create"],["create"]]' ".state/$side.json" >/dev/null
done
