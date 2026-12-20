# VPC, subnets and routing for prod. Other units depend on this one.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Pull the CIDR and NAT setting from env.hcl so dev and prod share this file shape.
locals {
  env_cfg = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  environment        = local.env_cfg.locals.environment
  vpc_cidr           = local.env_cfg.locals.vpc_cidr
  enable_nat_gateway = local.env_cfg.locals.enable_nat_gateway
}

# The double slash tells Terragrunt to copy the whole repo, so module paths keep working.
terraform {
  source = "${get_path_to_repo_root()}//modules/network"
}

inputs = {
  name               = "platform-${local.environment}"
  cidr_block         = local.vpc_cidr
  availability_zones = ["us-east-1a", "us-east-1b"]
  enable_nat_gateway = local.enable_nat_gateway
}
