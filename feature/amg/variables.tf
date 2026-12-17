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
  description = "Region where the Amazon Managed Grafana workspace will be deployed"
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
  description = "Name of the environment this Amazon Managed Grafana workspace will be deployed to (eg: dev, stg, prd)"
  type        = string

  validation {
    condition     = length(var.env) > 0 && length(var.env) <= 16
    error_message = "The `env` variable must be set and must have at most 16 characters."
  }
}

variable "logs_retention_days" {
  description = "Number of days to retain logs for the `datasrc` Lambda function"
  type        = number
  default     = 7
}

variable "data_source_account_ids" {
  description = "List of account IDs that are allowed to create data sources in the Amazon Managed Grafana workspace"
  type        = list(string)

  validation {
    condition     = length(var.data_source_account_ids) > 0
    error_message = "The `data_source_account_ids` variable must be set and must have at least one element."
  }
}
