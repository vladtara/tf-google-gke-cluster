#!/usr/bin/env bash
set -euo pipefail
umask 077
mkdir -p .state
export INFRACOST_SKIP_UPDATE_CHECK=true INFRACOST_ENABLE_CLOUD=false
# A per-run credential authenticates only to our own loopback price book.
export INFRACOST_API_KEY
INFRACOST_API_KEY=$(python3 -c 'import secrets; print(secrets.token_hex(32))')
portfile=$(mktemp .state/port.XXXXXX)
python3 scripts/prices.py "$portfile" >.state/prices.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; unlink "$portfile"' EXIT
for i in {1..50}; do
  [[ -s $portfile ]] && break
  sleep 0.1
done
[[ -s $portfile ]]
export INFRACOST_PRICING_API_ENDPOINT="http://127.0.0.1:$(cat "$portfile")"
export INFRACOST_DASHBOARD_API_ENDPOINT="$INFRACOST_PRICING_API_ENDPOINT"
ic() { .tools/infracost-linux-amd64 "$@" --no-color; }
ic breakdown --path .state/base.json --project-name zonal-gke --format json --out-file .state/cost-base.json
ic diff --path .state/head.json --project-name zonal-gke --compare-to .state/cost-base.json --format json --out-file .state/diff.json
ic output --path .state/diff.json --format diff
python3 scripts/report.py
