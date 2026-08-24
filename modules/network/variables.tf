variable "name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "enable_vpc_flow_logs" {
  description = "Flow Logs incur CloudWatch ingestion/storage charges and are disabled by the cost-first root module."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
