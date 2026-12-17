data "aws_caller_identity" "current" {}

locals {
  account_id  = data.aws_caller_identity.current.account_id
  domain_name = "${var.org}-${var.project}-${var.realm}"
  kms_alias   = "codeartifact-${var.org}-${var.project}-${var.env}"

  default_tags = {
    FeatureSource  = "feature/codeartifact"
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
