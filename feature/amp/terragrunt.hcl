# Required values:
#
#     values.enabled: Whether to enable or disable this feature
#     values.version: The version of the feature
#     values.account_type: Type of AWS account, either "common" or "app"
#     values.realm: Either `nonprod` or `prod`
#     values.env: Name of the environment, eg: `dev`, `stg`, `prd`
#     values.region: Region where this feature is deployed into
#     values.logs_retention_days: How many days to keep AMP logs
#     values.common_account_id: ID of the common account associated with this account
#     values.common_account_env: Environment of the common account associated with this account
#

include "global" {
  path   = find_in_parent_folders("global.hcl")
  expose = true
}

locals {
  unit_name = "feature-amp"
  enabled   = try(values.enabled, false)
  tf_bucket = "${include.global.locals.tf_bucket_prefix}-${values.account_type}-${values.realm}-${values.env}-${values.region}-tf"
}

exclude {
  if      = !local.enabled
  actions = ["plan", "apply"]
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    terraform {
      backend "s3" {
        bucket       = "${local.tf_bucket}"
        key          = "${local.unit_name}/tofu.tfstate"
        region       = "${values.region}"
        encrypt      = true
        use_lockfile = true
      }
    }
EOF
}

terraform {
  source = "."
}

inputs = {
  feature_version     = values.version
  org                 = include.global.locals.org
  project             = include.global.locals.project
  region              = values.region
  realm               = values.realm
  account_type        = values.account_type
  env                 = values.env
  logs_retention_days = values.logs_retention_days
  common_account_id   = values.common_account_id
  common_account_env  = values.common_account_env
}
