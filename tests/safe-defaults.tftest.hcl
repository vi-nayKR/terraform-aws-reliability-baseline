mock_provider "aws" {}

run "cost_first_defaults" {
  command = plan

  variables {
    budget_alert_email = "sre-lab@example.com"
  }

  assert {
    condition     = output.service_enabled == false
    error_message = "Billable service resources must remain disabled by default."
  }

  assert {
    condition     = length(module.service) == 0
    error_message = "The service module must not be present in the default plan."
  }

  assert {
    condition     = module.cost_guardrails.budget_limit_usd == 25
    error_message = "The default monthly budget must remain USD 25."
  }

  assert {
    condition     = length(module.network.public_subnet_ids) == 2
    error_message = "The network module must plan one subnet in each of two AZs."
  }
}

run "explicit_service_plan" {
  command = plan

  variables {
    budget_alert_email = "sre-lab@example.com"
    enable_service     = true
    container_image    = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/reliability-demo@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    ecr_repository_arn = "arn:aws:ecr:ap-south-1:123456789012:repository/reliability-demo"
    certificate_arn    = "arn:aws:acm:ap-south-1:123456789012:certificate/00000000-0000-0000-0000-000000000000"
    allowed_ipv4_cidrs = ["203.0.113.10/32"]
  }

  assert {
    condition     = length(module.service) == 1
    error_message = "The service module must require an explicit enable flag and complete inputs."
  }

  assert {
    condition     = module.service[0].desired_count == 2
    error_message = "The enabled service must start with two tasks."
  }
}
