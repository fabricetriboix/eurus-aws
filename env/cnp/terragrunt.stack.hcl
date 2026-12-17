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

unit "amg" {
  expansion {
    count = length(local.regions)
  }
  enabled = local.global.locals.down_region != (count.index + 1)

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  # Version tags (feature-FEATURENAME-vX.Y.Z) use git subtrees (no path); branches need the feature path.
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//${can(regex("^feature-.+-v[0-9]+\\.[0-9]+\\.[0-9]+$", local.config.features.amg.version)) ? "" : "feature/amg"}?ref=${local.config.features.amg.version}"

  path = "feature-amg-${count.index}"

  values = {
    enabled                 = local.config.features.amg.enabled
    version                 = local.config.features.amg.version
    account_type            = local.config.account_type
    realm                   = local.config.realm
    env                     = local.config.env
    region                  = local.regions[count.index]
    logs_retention_days     = try(local.config.features.amg.logs_retention_days, 10)
    data_source_account_ids = compact([
      for id in split(",", get_env("APP_NONPROD_ACCOUNT_IDS", "")) : trimspace(id)
    ])
  }
}

unit "codeartifact" {
  expansion {
    count = length(local.regions)
  }
  enabled = local.global.locals.down_region != (count.index + 1)

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  # Version tags (feature-FEATURENAME-vX.Y.Z) use git subtrees (no path); branches need the feature path.
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//${can(regex("^feature-.+-v[0-9]+\\.[0-9]+\\.[0-9]+$", local.config.features.codeartifact.version)) ? "" : "feature/codeartifact"}?ref=${local.config.features.codeartifact.version}"

  path = "feature-codeartifact-${count.index}"

  values = {
    enabled                     = local.config.features.codeartifact.enabled
    version                     = local.config.features.codeartifact.version
    account_type                = local.config.account_type
    realm                       = local.config.realm
    env                         = local.config.env
    region                      = local.regions[count.index]
    public_repositories         = try(local.config.features.codeartifact.public_repositories, [])
    internal_formats            = try(local.config.features.codeartifact.internal_formats, [])
    internal_packages_namespace = try(local.config.features.codeartifact.internal_packages_namespace, null)
    internal_maven_namespace    = try(local.config.features.codeartifact.internal_maven_namespace, null)
  }
}

unit "ecr" {
  expansion {
    count = length(local.regions)
  }
  enabled = local.global.locals.down_region != (count.index + 1)

  # checkov:skip=CKV_TF_1,CKV_TF_2:False positives
  # Version tags (feature-FEATURENAME-vX.Y.Z) use git subtrees (no path); branches need the feature path.
  source = "git::https://github.com/fabricetriboix/eurus-aws.git//${can(regex("^feature-.+-v[0-9]+\\.[0-9]+\\.[0-9]+$", local.config.features.ecr.version)) ? "" : "feature/ecr"}?ref=${local.config.features.ecr.version}"

  path = "feature-ecr-${count.index}"

  values = {
    enabled             = local.config.features.ecr.enabled
    version             = local.config.features.ecr.version
    account_type        = local.config.account_type
    realm               = local.config.realm
    env                 = local.config.env
    region              = local.regions[count.index]
    retention_in_days   = try(local.config.features.ecr.retention_in_days, 90)
    replication_regions = [for i, r in local.regions : r if i != count.index]
  }
}
