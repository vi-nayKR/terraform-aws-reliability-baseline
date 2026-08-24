#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
expected_account="${EXPECTED_AWS_ACCOUNT_ID:-}"
expected_region="${EXPECTED_AWS_REGION:-ap-south-1}"
project_name="${PROJECT_NAME:-sre-reliability-lab}"
variable_file="${TFVARS_FILE:-$repo_root/terraform.tfvars}"
destroy_plan="$repo_root/destroy.tfplan"

if [[ "${CONFIRM_AWS_DESTROY:-}" != "destroy:${expected_account}:${expected_region}:${project_name}" ]]; then
  printf 'set CONFIRM_AWS_DESTROY=destroy:%s:%s:%s after resolving the exact target\n' "$expected_account" "$expected_region" "$project_name" >&2
  exit 1
fi
if [[ ! "$expected_account" =~ ^[0-9]{12}$ || ! -f "$variable_file" ]]; then
  printf 'exact account and variable file are required\n' >&2
  exit 1
fi

actual_account="$(aws sts get-caller-identity --query Account --output text)"
if [[ "$actual_account" != "$expected_account" ]]; then
  printf 'AWS account mismatch: expected %s, authenticated as %s\n' "$expected_account" "$actual_account" >&2
  exit 1
fi

cd "$repo_root"
terraform plan -destroy -input=false -var-file="$variable_file" -out="$destroy_plan"
terraform apply -input=false "$destroy_plan"
terraform state list

printf 'destroy applied; inspect the AWS bill and console for retained external resources\n'
