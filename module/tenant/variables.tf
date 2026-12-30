variable "org" {
  description = "The organization name"
  type        = string
}

variable "project" {
  description = "The project name"
  type        = string
}

variable "region" {
  description = "The region where the tenant will be deployed to"
  type        = string
}

variable "env" {
  description = "Name of the environment this tenant will be deployed to (eg: dev, stg, prd)"
  type        = string

  validation {
    condition     = length(var.env) > 0 && length(var.env) <= 16
    error_message = "The `env` variable must be set and must have at most 16 characters."
  }
}

variable "name" {
  description = "The tenant's name"
  type        = string

  validation {
    condition     = length(var.name) > 1 && length(var.name) < 17
    error_message = "Tenant name must be between 2 and 16 characters: ${var.name}."
  }

  validation {
    condition     = length(regexall("^[-a-z0-9]+$", var.name)) > 0
    error_message = "Tenant name must contain only lowercase letters, numbers and `-`: ${var.name}."
  }
}

variable "config" {
  description = "The configuration of the tenant"
  type        = any
}
