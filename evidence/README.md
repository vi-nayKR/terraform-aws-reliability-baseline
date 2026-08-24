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
