#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
expected_account="${EXPECTED_AWS_ACCOUNT_ID:-}"
expected_region="${EXPECTED_AWS_REGION:-ap-south-1}"
backend_config="${BACKEND_CONFIG:-$repo_root/backend.hcl}"
variable_file="${TFVARS_FILE:-$repo_root/terraform.tfvars}"
plan_file="${PLAN_FILE:-$repo_root/reliability.tfplan}"

for required_tool in aws terraform jq; do
  if ! command -v "$required_tool" >/dev/null; then
    printf 'missing required tool: %s\n' "$required_tool" >&2
    exit 1
  fi
done

if [[ ! "$expected_account" =~ ^[0-9]{12}$ ]]; then
  printf 'EXPECTED_AWS_ACCOUNT_ID must be the exact 12-digit target account\n' >&2
  exit 1
fi
for required_file in "$backend_config" "$variable_file"; do
  if [[ ! -f "$required_file" ]]; then
    printf 'required file is missing: %s\n' "$required_file" >&2
    exit 1
  fi
done
if [[ "${CONFIRM_AWS_PLAN:-}" != "plan:${expected_account}:${expected_region}" ]]; then
  printf 'set CONFIRM_AWS_PLAN=plan:%s:%s after reviewing account and region\n' "$expected_account" "$expected_region" >&2
  exit 1
fi

actual_account="$(aws sts get-caller-identity --query Account --output text)"
configured_region="$(aws configure get region || true)"
if [[ "$actual_account" != "$expected_account" ]]; then
  printf 'AWS account mismatch: expected %s, authenticated as %s\n' "$expected_account" "$actual_account" >&2
  exit 1
fi
if [[ "$configured_region" != "$expected_region" ]]; then
  printf 'AWS region mismatch: expected %s, configured as %s\n' "$expected_region" "$configured_region" >&2
  exit 1
fi

cd "$repo_root"
terraform init -input=false -reconfigure -backend-config="$backend_config"
terraform plan -input=false -var-file="$variable_file" -out="$plan_file"
terraform show -json "$plan_file" > "${plan_file}.json"

if jq -e '[.resource_changes[]? | select(.type == "aws_nat_gateway" or .type == "aws_eks_cluster")] | length > 0' "${plan_file}.json" >/dev/null; then
  printf 'plan contains a forbidden NAT Gateway or EKS cluster\n' >&2
  exit 1
fi
if ! jq -e '[.resource_changes[]? | select(.type == "aws_budgets_budget")] | length == 1' "${plan_file}.json" >/dev/null; then
  printf 'plan must contain exactly one AWS Budget guardrail\n' >&2
  exit 1
fi

printf 'review the saved plan before apply: %s\n' "$plan_file"
