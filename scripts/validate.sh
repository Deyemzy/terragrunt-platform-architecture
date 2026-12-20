#!/usr/bin/env bash
set -euo pipefail

# Runs every offline check: formatting, Terragrunt HCL, each module on its own,
# and each unit as Terragrunt renders it (module + generated provider/backend).
# Needs no AWS credentials, so it works in CI and locally.

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

# Use OpenTofu unless the caller already chose a binary.
export TG_TF_PATH="${TG_TF_PATH:-tofu}"
export TG_NO_TIPS=true

echo "==> Checking OpenTofu formatting"
tofu fmt -check -recursive modules

echo "==> Checking Terragrunt HCL formatting"
terragrunt hcl fmt --check

echo "==> Validating Terragrunt HCL"
terragrunt hcl validate

echo "==> Validating modules"
"$repo_root/scripts/validate-modules.sh"

# Modules pass on their own but can still break once Terragrunt adds its
# generated files (e.g. a duplicate required_providers block in provider.tf).
# Validate every unit as it will really run, without touching AWS:
#   - init -backend=false skips the S3 backend, so no credentials are needed
#   - --no-dependency-outputs uses each dependency's mock_outputs
#   - a throwaway download dir keeps this away from the .terragrunt-cache
#     folders used by real plan/apply runs
echo "==> Validating Terragrunt units"
cache_dir="$(mktemp -d)"
trap 'rm -rf "$cache_dir"' EXIT

tg_flags=(--download-dir "$cache_dir" --no-dependency-outputs --summary-disable)

(
  cd live
  terragrunt run --all "${tg_flags[@]}" -- init -backend=false -input=false >/dev/null
  terragrunt run --all "${tg_flags[@]}" --no-auto-init -- validate
)
