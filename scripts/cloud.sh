#!/usr/bin/env bash
set -euo pipefail
cd "$GITHUB_WORKSPACE"
docker run --rm -v "$PWD:/work" -w /work \
  -e INFRACOST_CLI_AUTHENTICATION_TOKEN -e GITHUB_TOKEN \
  -e GITHUB_ACTIONS -e GITHUB_REPOSITORY -e GITHUB_RUN_ID -e GITHUB_EVENT_NAME \
  -e GITHUB_HEAD_REF -e GITHUB_BASE_REF -e GITHUB_REF -e GITHUB_SHA -e GITHUB_ACTOR \
  -v "$GITHUB_EVENT_PATH:/event.json:ro" -e GITHUB_EVENT_PATH=/event.json \
  ghcr.io/infracost/ci:2@sha256:0048e6b310fa98a0aa85ca8ea355f219b100bf7d66ac525fb3218035ed444bf4 \
  diff --base-path base --head-path head
