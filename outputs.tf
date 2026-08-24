output "vpc_id" {
  description = "Lab VPC identifier."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet identifiers, one per configured AZ."
  value       = module.network.public_subnet_ids
}

output "budget_name" {
  description = "AWS Budget guardrail name."
  value       = module.cost_guardrails.budget_name
}

output "service_hostname" {
  description = "Optional ALB hostname; null when the billable service path is disabled."
  value       = var.enable_service ? module.service[0].load_balancer_dns_name : null
}

output "service_enabled" {
  description = "Whether the billable service module is present in this plan."
  value       = var.enable_service
}
