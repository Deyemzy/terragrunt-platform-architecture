include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_cfg = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  environment        = local.env_cfg.locals.environment
  vpc_cidr           = local.env_cfg.locals.vpc_cidr
  enable_nat_gateway = local.env_cfg.locals.enable_nat_gateway
}

terraform {
  source = "${get_path_to_repo_root()}//modules/network"
}

inputs = {
  name               = "platform-${local.environment}"
  cidr_block         = local.vpc_cidr
  availability_zones = ["us-east-1a", "us-east-1b"]
  enable_nat_gateway = local.enable_nat_gateway
}
