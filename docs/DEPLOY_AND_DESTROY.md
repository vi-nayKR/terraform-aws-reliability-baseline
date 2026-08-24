# Deployment and Destroy Runbook

## Pre-deploy gate

- dedicated non-production account selected;
- account and region printed from `aws sts get-caller-identity` and CLI config;
- remote state exists and recovery is understood;
- budget email is real and monitored;
- current price estimate reviewed;
- image digest, certificate and allowlist are correct;
- teardown owner/time are recorded;
- no NAT Gateway or EKS appears in plan JSON.

Run `scripts/preflight-plan.sh`, then review both the readable plan and JSON resource/change summary. A saved plan is immutable input to apply, but credentials and external state can still change between commands.

## Apply verification

Run `scripts/apply-and-verify.sh` only with the exact confirmation value. Verify:

1. AWS Budget exists and notifications are confirmed;
2. if enabled, ECS reaches two running/healthy tasks;
3. the certificate-valid external URL returns `/healthz` successfully;
4. ALB unhealthy-host alarm is OK and logs arrive encrypted;
5. the Terraform output and AWS console agree on account/region/resources.

## Failure and rollback drill

Publish a deliberately failing new image digest to a disposable task revision, observe the ECS deployment circuit breaker, and verify the prior task definition remains serving. Retain timestamps, ECS events, target health and request output. Do not call the circuit breaker “tested” before that run exists.

## Destroy

The destroy script requires `CONFIRM_AWS_DESTROY=destroy:ACCOUNT:REGION:PROJECT`. Review the destroy plan before apply. Afterwards:

- Terraform state should list no managed workload resources;
- inspect ALB, ECS, EC2 networking, CloudWatch, KMS and SNS consoles;
- keep or remove the budget deliberately;
- inspect billing after data catches up;
- record any retained backend bucket/state versions separately.

Destroy output proves Terraform issued successful deletions for tracked resources. It does not prove the whole account has no charges.
