# Runbook: ALB Unhealthy Targets

## Trigger

`UnHealthyHostCount > 0`, ECS deployment cannot reach steady state, or external health requests fail.

## Diagnose

1. Confirm target health reason and ECS service events.
2. Compare target group path/port/matcher with the image contract.
3. Verify task state, exit reason, logs and security-group references.
4. Check subnet routing, public-IP assignment, ECR pull and task execution-role errors.
5. Identify the last task definition that had healthy targets.

## Mitigate

Let the deployment circuit breaker roll back a failed revision. If it does not, update the service to the identified prior task definition only after verifying the image digest and configuration. Avoid widening ingress or assigning administrator IAM as a diagnostic shortcut.

## Verify

Two desired tasks are running, targets are healthy across the intended subnets, `/healthz` succeeds through the certificate-valid endpoint, alarms return to OK, and the causal event/log is retained.
