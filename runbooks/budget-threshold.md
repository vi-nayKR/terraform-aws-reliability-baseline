# Runbook: AWS Budget Threshold

## Trigger

Actual spend crosses 50% or 80% of the monthly budget, or forecast crosses 100%.

## Respond

1. Confirm the message originated from the configured AWS account and budget.
2. Inspect cost by service, region, usage type and tag; account for billing delay.
3. Compare running resources to the last Terraform state/plan and look for untracked/manual resources.
4. Stop the exercise or create a reviewed destroy plan when continued spend is not intentional.
5. Check delayed resources such as logs, snapshots, public IPv4, KMS keys and data transfer.

## Boundary

An email does not stop spend. Do not wait for the 100% forecast notification when the resource is accidental or the teardown window has passed.
