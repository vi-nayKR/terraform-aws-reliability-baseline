variable "name" {
  type = string
}

variable "monthly_limit_usd" {
  type = number
}

variable "alert_email" {
  type      = string
  sensitive = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
