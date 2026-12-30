# Required values:
#
#     values.enabled: Whether to enable or disable this feature
#     values.version: The version of the feature
#     values.account_type: Type of AWS account, either "common" or "app"
#     values.realm: Either `nonprod` or `prod`
#     values.env: Name of the environment, eg: `dev`, `stg`, `prd`
#     values.region: Region where this feature is deployed into
#     values.retention_in_days: How many days to keep the images; set to 0 to keep indefinitely
#     values.replication_regions: List of regions where to replicate images

include "global" {
  path   = find_in_parent_folders("global.hcl")
  expose = true
}

locals {
  unit_name = "feature-ecr"
  enabled   = try(values.enabled, false)
  tf_bucket = "${include.global.locals.tf_bucket_prefix}-${values.account_type}-${values.realm}-${values.env}-${values.region}-tf"

  # Both the `prod` and `nonprod` ECRs only allow images from the `common-nonprod` accounts to be pushed to them.
  source_account_ids = compact([
    for id in split(",", get_env("COMMON_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
  ])

  # Any account can pull images from the `prod` ECR, but only `nonprod` accounts can pull images from the `nonprod` ECR
  pull_account_ids = compact(values.realm == "prod" ?
    concat([
      for id in split(",", get_env("COMMON_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
      ], [
      for id in split(",", get_env("COMMON_PROD_ACCOUNT_IDS", "")) : trimspace(id)
      ], [
      for id in split(",", get_env("APP_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
      ], [
      for id in split(",", get_env("APP_PROD_ACCOUNT_IDS", "")) : trimspace(id)
    ])
    : concat([
      for id in split(",", get_env("COMMON_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
      ], [
      for id in split(",", get_env("APP_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
  ]))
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
  source_account_ids  = local.source_account_ids
  pull_account_ids    = local.pull_account_ids
  retention_in_days   = values.retention_in_days
  replication_regions = values.replication_regions
}
