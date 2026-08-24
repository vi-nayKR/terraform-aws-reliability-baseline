# Cost Boundary

Pricing changes by region, date, usage and account agreement. Recalculate immediately before each apply; do not copy a number from this document into a resume.

## Official facts driving the defaults

- [AWS Budgets monitoring](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/) can send threshold alerts without a monitoring charge, while action-enabled budgets and reports have separate pricing.
- [NAT Gateway pricing](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-pricing.html) includes an availability-hour charge and per-GB processing, plus applicable data transfer.
- [Application Load Balancer pricing](https://aws.amazon.com/elasticloadbalancing/pricing/) includes each running hour or partial hour and capacity-unit usage.
- [AWS VPC pricing](https://aws.amazon.com/vpc/pricing/) states that public IPv4 addresses can incur charges.
- [AWS Pricing Calculator](https://calculator.aws/) is the pre-deploy estimate source; actual billing still depends on real use and taxes.

## Resource boundary

| Resource group | Default | Cost note |
| --- | --- | --- |
| VPC, route table, subnets, internet gateway | On | No NAT or public workload IP is created by the default plan |
| AWS Budget + SNS email | On | Budget monitoring is a warning mechanism, not a spend stop |
| VPC Flow Logs | Off | Ingestion and retention can grow with traffic |
| ALB | Off | Fixed running-hour plus variable LCU usage |
| Two Fargate tasks | Off | CPU, memory and public IPv4 usage are billable |
| Customer KMS key and encrypted log group | Off with service | Recurring key plus logs/metrics usage |
| NAT Gateway | Forbidden by preflight | Hourly plus per-GB processing; not needed for the selected lab path |
| EKS | Forbidden by preflight | Duplicates the Kubernetes project and expands fixed/operational cost |

## Before enabling the service

1. Generate a public AWS Pricing Calculator workload estimate for the exact region, task size, ALB hours, public IPv4 count, logs and KMS key.
2. Save the estimate URL or export under private evidence; record the date and assumptions.
3. Set the budget below the maximum amount you are willing to spend, but assume notifications can lag.
4. Verify the notification email and billing contacts.
5. Set a calendar teardown time and run the destroy plan the same day unless continued operation is intentional.
6. Inspect Cost Explorer/billing after destroy for delayed or externally retained resources.
