# Evidence Contract

`evidence/runtime/` is ignored. A real exercise record must include:

- commit SHA, UTC timestamp, AWS region and redacted account identifier;
- Terraform and provider versions plus lock-file hash;
- current pricing-estimate assumptions and budget amount;
- sanitized plan resource/change summary;
- apply output and budget-notification confirmation;
- end-to-end health result and alarm state;
- controlled failed-deployment symptom and rollback result;
- destroy plan/apply output plus delayed billing inspection;
- explicit invalidating conditions and untested paths.

Never commit state, saved plans, plan JSON, email addresses, account IDs, credentials or private endpoints.

## Accepted validation-only run

- commit: `6608f4519de734f342f89519126a21d912bcdd3e`
- workflow: [run 32759086566](https://github.com/vi-nayKR/terraform-aws-reliability-baseline/actions/runs/32759086566)
- executed: 2026-08-24 17:52–17:53 UTC
- environment: GitHub-hosted Linux runner; Terraform `1.15.9`; AWS provider `6.61.0`; mocked provider only
- result: format/init/validate passed; two Terraform plan tests passed; TFLint passed; Checkov reported 107 passed checks, zero failed checks, and three inline KMS-policy exceptions with source rationale; Gitleaks and ShellCheck passed

This is source, plan-contract, policy, and test evidence. It contains no AWS API call, resource apply, health check, alarm, charge, or destroy result, and it must never be cited as deployed AWS experience.
