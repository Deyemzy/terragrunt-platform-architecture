#!/usr/bin/env bash
set -euo pipefail

# Runs every offline check: formatting, Terragrunt HCL and module validation.
# Needs no AWS credentials, so it works in CI and locally.

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

# Use OpenTofu unless the caller already chose a binary.
export TG_TF_PATH="${TG_TF_PATH:-tofu}"

echo "==> Checking OpenTofu formatting"
tofu fmt -check -recursive modules

echo "==> Checking Terragrunt HCL formatting"
terragrunt hcl fmt --check

echo "==> Validating Terragrunt HCL"
terragrunt hcl validate

echo "==> Validating modules"
"$repo_root/scripts/validate-modules.sh"
