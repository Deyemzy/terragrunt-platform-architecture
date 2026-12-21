# VPC flow logs for prod, delivered to a dedicated S3 bucket.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Retention and force_destroy differ per environment, so they live in env.hcl.
locals {
  env_cfg = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  environment             = local.env_cfg.locals.environment
  flow_log_retention_days = local.env_cfg.locals.flow_log_retention_days
  flow_log_force_destroy  = local.env_cfg.locals.flow_log_force_destroy
}

terraform {
  source = "${get_path_to_repo_root()}//modules/flow-logs"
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
  name           = "platform-${local.environment}"
  vpc_id         = dependency.network.outputs.vpc_id
  traffic_type   = "ALL"
  retention_days = local.flow_log_retention_days
  force_destroy  = local.flow_log_force_destroy
}
