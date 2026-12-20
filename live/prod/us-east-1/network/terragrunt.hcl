# VPC, subnets and routing for prod. Other units depend on this one.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# CIDR and NAT come from env.hcl and AZs from region.hcl, so per-location
# settings live in those files, not here.
locals {
  env_cfg    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_cfg = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  environment        = local.env_cfg.locals.environment
  vpc_cidr           = local.env_cfg.locals.vpc_cidr
  enable_nat_gateway = local.env_cfg.locals.enable_nat_gateway
  availability_zones = local.region_cfg.locals.availability_zones
}

# The double slash tells Terragrunt to copy the whole repo, so module paths keep working.
terraform {
  source = "${get_path_to_repo_root()}//modules/network"
}

inputs = {
  name               = "platform-${local.environment}"
  cidr_block         = local.vpc_cidr
  availability_zones = local.availability_zones
  enable_nat_gateway = local.enable_nat_gateway
}
