variable "feature_version" {
  description = "Version of the feature"
  type        = string
}

variable "org" {
  description = "Name of the organization"
  type        = string
}

variable "project" {
  description = "Name of the project"
  type        = string
}

variable "region" {
  description = "Region where the Amazon Managed Prometheus workspace will be deployed"
  type        = string
}

variable "realm" {
  description = "Name of the realm"
  type        = string
}

variable "account_type" {
  description = "Type of the account"
  type        = string
}

variable "env" {
  description = "Name of the environment this Amazon Managed Prometheus workspace will be deployed to (eg: dev, stg, prd)"
  type        = string

  validation {
    condition     = length(var.env) > 0 && length(var.env) <= 16
    error_message = "The `env` variable must be set and must have at most 16 characters."
  }
}

variable "logs_retention_days" {
  description = "Number of days to retain Amazon Managed Prometheus logs"
  type        = number
  default     = 30
}

variable "common_account_id" {
  description = "ID of the common account associated with this account"
  type        = string

  validation {
    condition     = length(var.common_account_id) == 12
    error_message = "The `common_account_id` variable must be set and must have 12 characters."
  }
}

variable "common_account_env" {
  description = "Environment of the common account associated with this account"
  type        = string
}
