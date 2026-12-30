variable "org" {
  description = "The organization name"
  type        = string
}

variable "project" {
  description = "The project name"
  type        = string
}

variable "env" {
  description = "Name of the environment this ECS cluster will be deployed to (eg: dev, stg, prd)"
  type        = string

  validation {
    condition     = length(var.env) > 0 && length(var.env) <= 16
    error_message = "The `env` variable must be set and must have at most 16 characters."
  }
}

variable "region" {
  description = "The region where the ECS cluster is located"
  type        = string
}

variable "cluster_name_prefix" {
  description = "The prefix of the ECS cluster name"
  type        = string

  validation {
    condition     = length(var.cluster_name_prefix) > 1 && length(var.cluster_name_prefix) <= 16
    error_message = "The `cluster_name_prefix` variable must be set and must have at most 16 characters and at least 2 characters."
  }

  validation {
    condition     = can(regex("^[-a-z0-9]+$", var.cluster_name_prefix))
    error_message = "The `cluster_name_prefix` variable must contain only lowercase alphanumeric characters."
  }
}

variable "logs_retention_days" {
  description = "The number of days to retain the logs of the ECS cluster"
  type        = number
  default     = 365

  validation {
    condition     = var.logs_retention_days >= 1
    error_message = "The `logs_retention_days` variable must be at least 1."
  }
}

variable "extra_tags" {
  description = "Extra tags to add to the ECS cluster"
  type        = map(string)
  default     = {}
}
