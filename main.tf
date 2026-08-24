module "network" {
  source = "./modules/network"

  name                 = var.project_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  enable_vpc_flow_logs = false
  tags                 = local.common_tags
}

module "cost_guardrails" {
  source = "./modules/cost-guardrails"

  name              = var.project_name
  monthly_limit_usd = var.budget_limit_usd
  alert_email       = var.budget_alert_email
  tags              = local.common_tags
}

module "service" {
  count  = var.enable_service ? 1 : 0
  source = "./modules/service"

  name               = var.project_name
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  allowed_ipv4_cidrs = var.allowed_ipv4_cidrs
  certificate_arn    = var.certificate_arn
  container_image    = var.container_image
  ecr_repository_arn = var.ecr_repository_arn
  desired_count      = var.desired_count
  alarm_topic_arn    = module.cost_guardrails.alarm_topic_arn
  tags               = local.common_tags

  depends_on = [module.cost_guardrails]
}
