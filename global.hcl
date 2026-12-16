locals {
  regions = [get_env("AWS_REGION1"), get_env("AWS_REGION2")]
  org     = get_env("ORG")
  project = get_env("PROJECT")

  # DOWN_REGION can be either "0" or "1"; "-1" means no region is down
  down_region = tonumber(get_env("DOWN_REGION", "-1"))

  tf_bucket_prefix = "${local.org}-${local.project}"

  # The name of the buckets that contains the OpenTofu state files is formed
  # like so: "{tf_bucket_prefix}-{account_type}-{realm}-{env}-{region}-tf"
  #
  # Examples:
  #   - "ft-eurus-common-nonprod-cnp-eu-west-1-tf"
  #   - "ft-eurus-app-prod-prd-eu-west-2-tf
}
