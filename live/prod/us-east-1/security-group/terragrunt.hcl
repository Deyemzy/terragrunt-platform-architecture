# Default workload security group, placed in the VPC created by ../network.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_cfg     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env_cfg.locals.environment
}

terraform {
  source = "${get_path_to_repo_root()}//modules/security-group"
}

# Mock outputs let validate and plan run before the network unit exists.
dependency "network" {
  config_path = "../network"

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  mock_outputs = {
    vpc_id = "vpc-00000000000000000"
  }
}

inputs = {
  name        = "platform-${local.environment}-workload"
  description = "Default workload security group for ${local.environment}"
  vpc_id      = dependency.network.outputs.vpc_id
}
