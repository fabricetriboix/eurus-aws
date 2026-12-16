data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  kms_alias  = "amp-${var.org}-${var.project}-${var.env}"

  default_tags = {
    FeatureSource  = "feature/amp"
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
