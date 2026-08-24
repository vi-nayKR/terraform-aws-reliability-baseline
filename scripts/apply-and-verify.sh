#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
expected_account="${EXPECTED_AWS_ACCOUNT_ID:-}"
expected_region="${EXPECTED_AWS_REGION:-ap-south-1}"
plan_file="${PLAN_FILE:-$repo_root/reliability.tfplan}"

for required_tool in aws terraform jq curl; do
  if ! command -v "$required_tool" >/dev/null; then
    printf 'missing required tool: %s\n' "$required_tool" >&2
    exit 1
  fi
done
if [[ ! "$expected_account" =~ ^[0-9]{12}$ ]]; then
  printf 'EXPECTED_AWS_ACCOUNT_ID must be the exact 12-digit target account\n' >&2
  exit 1
fi
if [[ "${CONFIRM_AWS_APPLY:-}" != "apply:${expected_account}:${expected_region}" ]]; then
  printf 'set CONFIRM_AWS_APPLY=apply:%s:%s only after reviewing the saved plan\n' "$expected_account" "$expected_region" >&2
  exit 1
fi
if [[ ! -f "$plan_file" || ! -f "${plan_file}.json" ]]; then
  printf 'run preflight-plan.sh and retain both plan files first\n' >&2
  exit 1
fi

actual_account="$(aws sts get-caller-identity --query Account --output text)"
if [[ "$actual_account" != "$expected_account" ]]; then
  printf 'AWS account mismatch: expected %s, authenticated as %s\n' "$expected_account" "$actual_account" >&2
  exit 1
fi

cd "$repo_root"
terraform apply -input=false "$plan_file"

budget_name="$(terraform output -raw budget_name)"
aws budgets describe-budget --account-id "$expected_account" --budget-name "$budget_name" >/dev/null

service_enabled="$(terraform output -raw service_enabled)"
if [[ "$service_enabled" == "true" ]]; then
  if [[ -z "${SERVICE_URL:-}" || "$SERVICE_URL" != https://* ]]; then
    printf 'SERVICE_URL must be the certificate-valid HTTPS endpoint for verification\n' >&2
    exit 1
  fi
  curl --fail --silent --show-error --max-time 10 "$SERVICE_URL/healthz" >/dev/null
fi

printf 'apply and health verification completed; confirm the notification email separately\n'
