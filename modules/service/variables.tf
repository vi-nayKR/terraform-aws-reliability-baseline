variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "allowed_ipv4_cidrs" {
  type = list(string)
}

variable "certificate_arn" {
  type = string
}

variable "container_image" {
  type = string

  validation {
    condition     = can(regex("@sha256:[a-f0-9]{64}$", var.container_image))
    error_message = "container_image must be pinned by sha256 digest."
  }
}

variable "ecr_repository_arn" {
  type = string
}

variable "desired_count" {
  type = number
}

variable "alarm_topic_arn" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
