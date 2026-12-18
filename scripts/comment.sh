#!/usr/bin/env bash
set -euo pipefail
marker='<!-- zonal-gke-infracost -->'
{
  echo "$marker"
  echo "Infracost CLI v0.10.54 · [local Google Cloud list prices](https://github.com/$GITHUB_REPOSITORY/blob/$HEAD_SHA/README.md) · 730 h/month, before credits."
  echo
  python3 - <<'PY'
import json
r = json.load(open(".state/report.json"))
print("**Monthly cost**  ${:,.2f} → ${:,.2f} ({:+,.2f} USD)".format(
    float(r["base"]["usd"]), float(r["head"]["usd"]), float(r["delta"])))
PY
  echo
  INFRACOST_SKIP_UPDATE_CHECK=true .tools/infracost-linux-amd64 output --path .state/diff.json --format github-comment
} >.state/comment.md
endpoint="repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments"
id=$(gh api "$endpoint" --paginate --jq '.[] | select(.user.login == "github-actions[bot]" and (.body | contains("<!-- zonal-gke-infracost -->"))) | .id' | head -1)
if [[ -n $id ]]; then
  gh api -X PATCH "repos/$GITHUB_REPOSITORY/issues/comments/$id" -F body=@.state/comment.md --silent
else
  gh api -X POST "$endpoint" -F body=@.state/comment.md --silent
fi
