# Terraform AWS Reliability Baseline

[![ci](https://github.com/vi-nayKR/terraform-aws-reliability-baseline/actions/workflows/ci.yml/badge.svg)](https://github.com/vi-nayKR/terraform-aws-reliability-baseline/actions/workflows/ci.yml)

A cost-bounded AWS infrastructure lab that separates free/low-cost guardrails from an explicitly enabled service path. Terraform composes a two-AZ VPC, AWS Budget notifications, encrypted SNS alerts, and an optional HTTPS ALB plus two-task ECS Fargate service with deployment rollback, autoscaling, encrypted logs and CloudWatch alarms.

## Current evidence status

The repository is safe to validate without AWS credentials. CI uses Terraform's mocked AWS provider to plan both the cost-first default and the explicitly enabled service path, then runs format, validate, Terraform tests, TFLint, Checkov and Gitleaks.

No AWS apply/destroy evidence exists yet. Until a real account run is completed and retained, do not claim deployed AWS ownership, live multi-AZ availability, a measured cloud cost, or successful disaster recovery.

Reference validation: [successful run `32759086566`](https://github.com/vi-nayKR/terraform-aws-reliability-baseline/actions/runs/32759086566), commit `6608f45`. It is mocked-provider evidence only.

## Cost-first invariant

`enable_service` defaults to `false`. The default plan contains:

- one VPC, internet gateway, route table and two subnets without public IP auto-assignment;
- one monthly AWS Budget with 50%/80% actual and 100% forecast notifications;
- one AWS-managed-key-encrypted SNS topic and email subscription.

It does not create NAT Gateway, EKS, ALB, ECS tasks, KMS customer keys or public IPv4 addresses for workloads. A budget is an alert, not a hard cap.

Enabling the service requires all of these explicit inputs:

- a private ECR image pinned by SHA-256 digest;
- its narrow repository ARN;
- an ACM certificate ARN;
- at least one restricted IPv4 source CIDR; `0.0.0.0/0` is rejected;
- `enable_service = true`.

## Architecture

```text
AWS Budget ──────────────► email thresholds
      │
      └── created before optional service module

restricted HTTPS clients
          │ :443
          ▼
Application Load Balancer ── health check /healthz
          │ :8080, SG reference only
          ▼
ECS Fargate Service (desired=2, two AZ subnets)
          ├── deployment circuit breaker + rollback
          ├── CPU target tracking (2–4 tasks)
          ├── encrypted CloudWatch logs
          └── unhealthy-host, target-5xx and CPU alarms ──► SNS
```

The tasks use public subnets and explicit public IPs only when enabled, avoiding a continuously billed NAT Gateway for this small lab. Security groups restrict inbound service traffic to the ALB; task egress is HTTPS-only. This is a cost/security trade-off, not a universal production design.

See [architecture decisions](docs/ARCHITECTURE.md) and [cost boundary](docs/COST_BOUNDARY.md).

## Validate without AWS

Requirements: Terraform 1.15.9, TFLint 0.64.0, Checkov 3.3.13 and Gitleaks 8.30.1.

```bash
./scripts/validate.sh
```

The committed provider lock file must cover the platform running CI and the local development platform.

## Plan and deploy deliberately

1. Create a dedicated state bucket outside this configuration and copy `backend.hcl.example` to ignored `backend.hcl`.
2. Copy `terraform.tfvars.example` to ignored `terraform.tfvars`; use a dedicated lab account and a real notification email.
3. Confirm the AWS Budget email/subscription behavior before enabling service resources.
4. Generate a saved plan with the account/region guard:

```bash
export EXPECTED_AWS_ACCOUNT_ID=123456789012
export EXPECTED_AWS_REGION=ap-south-1
export CONFIRM_AWS_PLAN=plan:123456789012:ap-south-1
./scripts/preflight-plan.sh
```

5. Review the human plan and `reliability.tfplan.json`, including every billable resource.
6. Apply only with a second explicit confirmation:

```bash
export CONFIRM_AWS_APPLY=apply:123456789012:ap-south-1
./scripts/apply-and-verify.sh
```

7. Retain sanitized evidence, then destroy using [the destroy runbook](docs/DEPLOY_AND_DESTROY.md).

These commands are documentation, not authorization to operate an account. The current repository has not run them against AWS.

## Reliability and security controls

- two AZ subnets and two desired tasks when the service is enabled;
- ALB target health checks and ECS deployment circuit-breaker rollback;
- 100% minimum healthy/200% maximum deployment percentages;
- digest-pinned ECR image and least-scope image-pull/log-write execution policy;
- empty task role with no application AWS permissions;
- non-root read-only container, dropped Linux capabilities and init process;
- TLS-only allowlisted ingress and security-group-to-security-group task access;
- KMS-encrypted logs, rotation, 14-day retention and symptom alarms;
- remote-state configuration with encryption and native S3 lockfile guidance;
- account/region confirmation, saved plans, denied NAT/EKS resource types and explicit destroy confirmation.

## Repository map

```text
modules/network/          VPC, two subnets and optional Flow Logs
modules/cost-guardrails/ AWS Budget and encrypted SNS notifications
modules/service/          optional ALB, ECS, IAM, KMS, logs, scaling and alarms
tests/                    mocked-provider plan assertions
scripts/                  validation and guarded plan/apply/destroy workflow
docs/                     architecture, cost, state, security and runbooks
evidence/                 evidence contract; runtime output is ignored
postmortems/              exercise template
```

## Not proven

- no real AWS resources have been created or destroyed from this repository;
- no end-to-end health gate, rollback or alarm has fired in AWS;
- no actual bill, cost estimate or Free Tier eligibility has been recorded;
- no load, zone-loss, task-loss or credential-rotation exercise has run;
- the simple public-subnet Fargate path is not a private multi-tier enterprise reference.

Read [limitations](docs/LIMITATIONS.md) before using any portfolio statement.
