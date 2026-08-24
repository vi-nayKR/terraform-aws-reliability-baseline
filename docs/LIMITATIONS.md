# Limitations and Not-Yet-Proven Claims

- CI plans against a mocked provider; it cannot prove AWS API permissions, quotas, eventual consistency or regional availability.
- Availability-zone names and ACM/ECR inputs must be valid in the selected account.
- A budget notification may lag spend and never blocks charges.
- The service image must satisfy the non-root/read-only/port-8080/`/healthz` contract; CI does not build that image here.
- The plan has no DNS record, WAF, ALB access log bucket, private endpoints, NAT, database, backup or disaster-recovery path.
- Two tasks across subnet AZs are desired configuration, not measured availability.
- `LATEST` Fargate platform is convenient but less reproducible than a reviewed explicit platform version.
- No real apply, alarm, circuit-breaker rollback, health gate or destroy has been evidenced.
- Checkov exceptions are project-specific trade-offs and not a blanket security approval.

The repository becomes pin-ready only after a real lab account run retains sanitized plan/apply/health/failure/destroy evidence and a completed postmortem.
