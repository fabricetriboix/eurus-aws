data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  kms_alias  = "ecr-${var.org}-${var.project}-${var.env}"

  source_account_ids = toset(concat([local.account_id], var.source_account_ids))
  pull_account_ids   = toset(concat([local.account_id], var.pull_account_ids))

  default_tags = {
    FeatureSource  = "feature/ecr"
    FeatureVersion = var.feature_version
    Organisation   = var.org
    Project        = var.project
    Region         = var.region
    Realm          = var.realm
    AccountType    = var.account_type
    Environment    = var.env
    Tenant         = "plf"
    ManagedBy      = "OpenTofu"
  }
}
