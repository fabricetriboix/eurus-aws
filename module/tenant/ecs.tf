module "ecs" {
  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  #source = "git::https://github.com/fabricetriboix/eurus-aws.git?ref=module-ecs-v1.1.3"
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//module/ecs?ref=feat-tenants"

  org                 = var.org
  project             = var.project
  env                 = var.env
  region              = var.region
  cluster_name_prefix = "tenant-${var.name}"
  logs_retention_days = try(var.config.logs_retention_days, null)
  extra_tags = {
    Tenant = var.name
  }
}
