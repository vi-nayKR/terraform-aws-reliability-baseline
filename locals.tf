locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Repository  = "vi-nayKR/terraform-aws-reliability-baseline"
    CostCenter  = "sre-lab"
  }
}
