# State and Secret Boundary

## Remote state

The backend bucket must be created separately because Terraform cannot safely use a backend that it is simultaneously creating. Minimum controls:

- dedicated bucket in the intended account/region;
- Block Public Access;
- versioning and encryption;
- least-privilege read/write/delete access to one state prefix;
- native S3 lockfile enabled;
- CloudTrail/audit decision documented;
- tested state-version recovery.

Do not commit `backend.hcl`, state, plans or plan JSON. Plan JSON can include sensitive variable values even when terminal output redacts them.

## Credentials

Use short-lived AWS Identity Center/role credentials. Do not store access keys in Terraform variables, shell history, `.env`, CI repository secrets for this validation-only workflow, or state.

## Email privacy

The budget/SNS recipient is stored in state. Use an appropriate lab address and protect state accordingly. Public evidence must redact account IDs, emails, ARNs that identify private infrastructure, and any signed URLs/tokens.
