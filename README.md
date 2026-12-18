# GKE cost review before deployment

This fork compares the zonal GKE node pool on main with each pull request.
The required GitHub Actions check runs Terraform and the open-source
[Infracost CLI](https://github.com/infracost/infracost/releases/tag/v0.10.54).
The workflow posts its cost diff to same-repository PRs and updates the comment
on subsequent pushes. No step applies the plan.

## Run locally

On Linux amd64 install Rune, Git, curl, tar, unzip, Python 3 and jq. Check out
the PR branch with a local main branch, then run `rune run`. The workflow uses
`BASE_DIR` for a separate checkout of the exact base SHA. `rune plan` runs
Terraform 1.17.3 init, fmt, validate and plan for both versions in fresh
directories using a nonfunctional placeholder credential and disabled refresh.
This checks planned resources without validating Google Cloud access or quota.
The provider warns about the explicit bootstrap pool removal. We retain it so
the pinned estimator excludes that temporary pool.

## Cost assumptions

The loopback price service in `scripts/prices.py` authenticates the CLI with
an ephemeral local key. It serves only the relevant USD list prices for this
example, checked on 2026-12-18. Update it when prices change. Infracost reads
the two plan JSON files, computes monthly costs and generates the GitHub report.
The unit rates below use 730 hours per month before credits and discounts.

| Component | Rate | Source |
| --- | ---: | --- |
| e2-standard-2 | $0.06701142/hour | [Iowa VM prices](https://cloud.google.com/products/compute/pricing/general-purpose) |
| e2-standard-4 | $0.13402284/hour | [Iowa VM prices](https://cloud.google.com/products/compute/pricing/general-purpose) |
| pd-balanced | $0.10/GiB-month | [Disk prices](https://cloud.google.com/compute/disks-image-pricing) |
| GKE management | $0.10/hour | [Cluster fees](https://cloud.google.com/kubernetes-engine/pricing) |

The estimate excludes traffic, external IPs, logging, usage and free-tier credits.
The location is us-central1-c. Each node has a 50 GiB boot disk. Incomplete or
unsupported estimates fail the check. Never commit plans, state or credentials.

## Optional Infracost Cloud

For an additional [hosted comparison](https://www.infracost.io/docs/integrations/github_actions/),
add the repository secret `INFRACOST_CLI_AUTHENTICATION_TOKEN` and rerun the
workflow. A same-repository PR then also runs `infracost-ci diff` with the
organization's prices. The CLI v2 login command for local use is
`infracost auth login --oauth-use-device-flow`.
