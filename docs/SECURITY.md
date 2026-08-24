# Security Model

## Implemented in code

- TLS listener with a modern policy and no HTTP listener;
- no `0.0.0.0/0` inbound allowlist;
- ALB-to-task access by security-group reference;
- digest-pinned private ECR input;
- execution role limited to the selected repository and log group;
- empty application task role;
- non-root, read-only container with all capabilities dropped;
- encrypted SNS and customer-key-encrypted application logs;
- KMS rotation and bounded log retention;
- default tags for ownership/cost identification;
- workflow `contents: read`, commit-pinned actions and no AWS credentials in CI;
- Gitleaks plus static Terraform security scanning.

## Intentional exceptions

- ALB deletion protection is off so the lab can be destroyed predictably.
- ALB access logging is not created by default; it needs a correctly governed S3 destination and cost decision.
- WAF is not created in the first cost-bounded slice.
- VPC Flow Logs are modeled but disabled by the root default due ingestion/storage cost.
- Fargate tasks use public IPs for ECR/AWS HTTPS access without NAT. They receive no direct inbound rule.
- Application log retention is fourteen days rather than the scanner's one-year policy, bounding lab cost and data exposure.

These choices are documented Checkov skips, not invisible scanner suppression. Re-evaluate them for any non-lab deployment.
