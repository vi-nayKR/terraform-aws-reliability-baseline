# Architecture Decisions

## Why ECS Fargate instead of EKS

Project 2 already demonstrates Kubernetes failure operations. Creating EKS here would add control-plane, networking and add-on cost without proving a distinct reliability question. Fargate keeps the AWS exercise focused on Terraform lifecycle, IAM, networking, load-balancer health, deployment rollback, observability and cost controls.

## Why the service is disabled by default

An ALB accrues an hourly charge plus capacity-unit usage, Fargate tasks consume billed CPU/memory, public IPv4 addresses are billed, customer-managed KMS keys have a recurring cost, and logs/metrics can accrue ingestion/storage charges. These resources require an explicit variable plus complete image, certificate and source-network inputs.

Terraform expresses the dependency from the service module to the cost-guardrail module. That orders API creation but does not prove the email recipient has confirmed the subscription or that billing data is instantaneous. The deployment procedure requires human confirmation before workload enablement.

## Network trade-off

The lab creates two public route-table subnets but disables automatic public IP assignment. When enabled, Fargate tasks explicitly receive public IPs so they can pull from ECR without a NAT Gateway. Their security group accepts only port 8080 from the ALB security group and permits egress only on TCP 443.

A private production service would commonly use private subnets plus correctly scoped VPC endpoints or redundant NAT, depending on dependency and cost requirements. One NAT creates an AZ dependency; one per AZ increases fixed hourly/data-processing cost. The lab chooses neither silently.

## Change safety

The ALB checks `/healthz`. ECS keeps at least 100% desired healthy capacity during deployment, allows up to 200%, waits for steady state, and enables the deployment circuit breaker with rollback. Images must be ECR digest references, so rollback does not depend on a mutable tag.

Health checks cannot validate business correctness. A real release should add an external post-deploy request, metrics comparison and controlled rollback criterion.

## State

The S3 backend block has no embedded account-specific values. Deployment requires a separately bootstrapped, versioned, public-blocked, encrypted state bucket and `use_lockfile = true`. State may contain the notification email and infrastructure identifiers; it is sensitive even when no password appears.
