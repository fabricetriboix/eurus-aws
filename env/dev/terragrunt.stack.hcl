locals {
  config      = yamldecode(file("${get_terragrunt_dir()}/config.yaml"))
  region_cfgs = local.config.features.networking.region_cfgs
  global      = read_terragrunt_config(find_in_parent_folders("global.hcl"))
  regions     = local.global.locals.regions
}

unit "networking" {
  expansion {
    count = length(local.regions)
  }
  enabled = local.global.locals.down_region != (count.index + 1)

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  # Version tags (feature-FEATURENAME-vX.Y.Z) use git subtrees (no path); branches need the feature path.
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//${can(regex("^feature-.+-v[0-9]+\\.[0-9]+\\.[0-9]+$", local.config.features.networking.version)) ? "" : "feature/networking"}?ref=${local.config.features.networking.version}"

  path = "feature-networking-${count.index}"

  values = {
    enabled                           = local.config.features.networking.enabled
    version                           = local.config.features.networking.version
    account_type                      = local.config.account_type
    realm                             = local.config.realm
    env                               = local.config.env
    region                            = local.regions[count.index]
    cidr                              = local.region_cfgs[count.index].cidr
    secondary_cidrs                   = try(local.region_cfgs[count.index].secondary_cidrs, null)
    enable_dhcp_options               = try(local.region_cfgs[count.index].enable_dhcp_options, false)
    dhcp_options_domain_name          = try(local.region_cfgs[count.index].dhcp_options_domain_name, null)
    dhcp_options_domain_name_servers  = try(local.region_cfgs[count.index].dhcp_options_domain_name_servers, null)
    dhcp_options_ntp_servers          = try(local.region_cfgs[count.index].dhcp_options_ntp_servers, null)
    dhcp_options_netbios_name_servers = try(local.region_cfgs[count.index].dhcp_options_netbios_name_servers, null)
    dhcp_options_netbios_node_type    = try(local.region_cfgs[count.index].dhcp_options_netbios_node_type, null)
    egress_subnets                    = try(local.region_cfgs[count.index].egress_subnets, null)
    platform_subnets                  = local.region_cfgs[count.index].platform_subnets
    enable_flow_logs                  = try(local.config.features.networking.enable_flow_logs, true)
    flow_logs_retention_days          = try(local.config.features.networking.flow_logs_retention_days, 7)
  }
}

unit "amp" {
  expansion {
    count = length(local.regions)
  }
  enabled = local.global.locals.down_region != (count.index + 1)

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  # Version tags (feature-FEATURENAME-vX.Y.Z) use git subtrees (no path); branches need the feature path.
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//${can(regex("^feature-.+-v[0-9]+\\.[0-9]+\\.[0-9]+$", local.config.features.amp.version)) ? "" : "feature/amp"}?ref=${local.config.features.amp.version}"

  path = "feature-amp-${count.index}"

  values = {
    enabled             = local.config.features.amp.enabled
    version             = local.config.features.amp.version
    account_type        = local.config.account_type
    realm               = local.config.realm
    env                 = local.config.env
    region              = local.regions[count.index]
    logs_retention_days = try(local.config.features.amp.logs_retention_days, 10)
    common_account_env  = local.config.features.amp.common_account_env
    common_account_id   = element(compact([
      for id in split(",", get_env("COMMON_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
    ]), 0)
  }
}

unit "tenants" {
  expansion {
    count = length(local.regions)
  }
  enabled = local.global.locals.down_region != (count.index + 1)

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  # Version tags (feature-FEATURENAME-vX.Y.Z) use git subtrees (no path); branches need the feature path.
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//${can(regex("^feature-.+-v[0-9]+\\.[0-9]+\\.[0-9]+$", local.config.features.tenants.version)) ? "" : "feature/tenants"}?ref=${local.config.features.tenants.version}"

  path = "feature-tenants-${count.index}"

  values = {
    enabled      = local.config.features.amp.enabled
    version      = local.config.features.amp.version
    account_type = local.config.account_type
    realm        = local.config.realm
    env          = local.config.env
    region       = local.regions[count.index]
    tenants_dir  = "${get_repo_root()}/tenants"
  }
}
