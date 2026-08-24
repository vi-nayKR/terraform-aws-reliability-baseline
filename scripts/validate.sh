#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

for required_tool in terraform tflint checkov gitleaks; do
  if ! command -v "$required_tool" >/dev/null; then
    printf 'missing required tool: %s\n' "$required_tool" >&2
    exit 1
  fi
done

terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform test

tflint --init
tflint --recursive

checkov --directory . --config-file .checkov.yml
gitleaks dir . --redact --no-banner

if command -v shellcheck >/dev/null; then
  find scripts -type f -name '*.sh' -exec shellcheck {} +
fi

printf 'Terraform reliability validation passed\n'
