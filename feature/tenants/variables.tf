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
  description = "Region where to manage the VPC"
  type        = string
}

variable "realm" {
  description = "Name of the realm this CodeArtifact domain will be configured for (eg: nonprod, prod)"
  type        = string

  validation {
    condition     = length(var.realm) > 0 && length(var.realm) <= 64
    error_message = "The `realm` variable must be set and must have at most 64 characters."
  }
}

variable "account_type" {
  description = "Type of the account"
  type        = string
}

variable "env" {
  description = "Name of the environment this VPC will be deployed to (eg: dev, stg, prd)"
  type        = string

  validation {
    condition     = length(var.env) > 0 && length(var.env) <= 16
    error_message = "The `env` variable must be set and must have at most 16 characters."
  }
}

variable "tenants_dir" {
  description = "Directory where tenant config files are stored"
  type        = string

  validation {
    condition     = fileexists("${var.tenants_dir}/plf/config.yaml")
    error_message = "The `tenants_dir` variable must point to a valid directory."
  }
}
