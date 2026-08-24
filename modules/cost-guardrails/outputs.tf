output "budget_name" {
  value = aws_budgets_budget.monthly.name
}

output "budget_limit_usd" {
  value = var.monthly_limit_usd
}

output "alarm_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
