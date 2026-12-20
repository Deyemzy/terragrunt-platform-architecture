#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for module in "$repo_root"/modules/*; do
  [[ -d "$module" ]] || continue
  echo "==> Validating ${module#$repo_root/}"
  tofu -chdir="$module" init -backend=false -input=false >/dev/null
  tofu -chdir="$module" validate
  rm -rf "$module/.terraform" "$module/.terraform.lock.hcl"
done
