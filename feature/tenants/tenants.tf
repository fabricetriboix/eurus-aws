locals {
  tenants = {
    for f in fileset(var.tenants_dir, "*/config.yaml") : basename(dirname(f)) => yamldecode(file("${var.tenants_dir}/${f}/config.yaml"))
  }
}

module "tenant" {
  for_each = local.tenants

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  #source = "git::https://github.com/fabricetriboix/eurus-aws.git//?ref=module-tenant-v1.0.0"
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//module/tenant?ref=feat-tenants"

  org     = var.org
  project = var.project
  region  = var.region
  env     = var.env
  name    = each.key
  config  = each.value
}
