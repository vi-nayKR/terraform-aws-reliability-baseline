variable "aws_region" {
  description = "AWS region for regional resources. The default is the Mumbai region."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short lowercase project identifier used in names and tags."
  type        = string
  default     = "sre-reliability-lab"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,23}$", var.project_name))
    error_message = "project_name must be 3–24 lowercase alphanumeric/hyphen characters and start with a letter."
  }
}

variable "environment" {
  description = "Environment label."
  type        = string
  default     = "lab"
}

variable "vpc_cidr" {
  description = "CIDR for the isolated lab VPC."
  type        = string
  default     = "10.42.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR."
  }
}

variable "availability_zones" {
  description = "Exactly two availability zones for the lab network and optional service."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "availability_zones must contain exactly two distinct zones."
  }
}

variable "public_subnet_cidrs" {
  description = "Two non-overlapping subnet CIDRs corresponding to availability_zones."
  type        = list(string)
  default     = ["10.42.0.0/24", "10.42.1.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2 && alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "public_subnet_cidrs must contain exactly two valid IPv4 CIDRs."
  }
}

variable "budget_limit_usd" {
  description = "Monthly AWS cost budget in USD. This is an alerting guardrail, not a hard spending cap."
  type        = number
  default     = 25

  validation {
    condition     = var.budget_limit_usd >= 1 && var.budget_limit_usd <= 500
    error_message = "budget_limit_usd must be between 1 and 500."
  }
}

variable "budget_alert_email" {
  description = "Email that must confirm AWS Budget/SNS notifications. It is stored in Terraform state."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$", var.budget_alert_email))
    error_message = "budget_alert_email must resemble a valid email address."
  }
}

variable "enable_service" {
  description = "Creates billable ALB, ECS Fargate, KMS, logs, alarms, and autoscaling resources when true."
  type        = bool
  default     = false
}

variable "container_image" {
  description = "Private ECR image pinned by sha256 digest. Required when enable_service is true."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_service || can(regex("^[0-9]{12}\\.dkr\\.ecr\\.[a-z0-9-]+\\.amazonaws\\.com/.+@sha256:[a-f0-9]{64}$", var.container_image))
    error_message = "enable_service requires a private ECR image URI pinned with @sha256:<64 hex characters>."
  }
}

variable "ecr_repository_arn" {
  description = "ARN of the private ECR repository containing container_image."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_service || can(regex("^arn:aws[a-z-]*:ecr:[a-z0-9-]+:[0-9]{12}:repository/.+$", var.ecr_repository_arn))
    error_message = "enable_service requires a valid ECR repository ARN."
  }
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the HTTPS listener. Required when enable_service is true."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_service || can(regex("^arn:aws[a-z-]*:acm:[a-z0-9-]+:[0-9]{12}:certificate/[a-f0-9-]+$", var.certificate_arn))
    error_message = "enable_service requires a valid ACM certificate ARN."
  }
}

variable "allowed_ipv4_cidrs" {
  description = "IPv4 CIDRs allowed to reach the optional HTTPS listener. Never defaults to the whole internet."
  type        = list(string)
  default     = []

  validation {
    condition = (
      (!var.enable_service || length(var.allowed_ipv4_cidrs) > 0) &&
      alltrue([for cidr in var.allowed_ipv4_cidrs : can(cidrnetmask(cidr)) && cidr != "0.0.0.0/0"])
    )
    error_message = "enable_service requires at least one valid, restricted IPv4 CIDR; 0.0.0.0/0 is forbidden."
  }
}

variable "desired_count" {
  description = "Desired ECS task count across two availability zones."
  type        = number
  default     = 2

  validation {
    condition     = var.desired_count >= 2 && var.desired_count <= 4
    error_message = "desired_count must be between 2 and 4."
  }
}
