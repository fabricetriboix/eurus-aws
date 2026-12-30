data "aws_caller_identity" "current" {
}

locals {
  account_id   = data.aws_caller_identity.current.account_id
  cluster_name = "${var.cluster_name_prefix}-${var.org}-${var.project}-${var.env}"
  kms_alias    = "ecs-${local.cluster_name}"

  tags = merge(var.extra_tags, {
    ModuleSource = "module/ecs"
  })
}
