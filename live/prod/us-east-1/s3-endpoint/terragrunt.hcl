# S3 gateway endpoint so private subnets reach S3 without a NAT Gateway.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_path_to_repo_root()}//modules/vpc-endpoints"
}

# Mock outputs let validate and plan run before the network unit exists.
dependency "network" {
  config_path = "../network"

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  mock_outputs = {
    vpc_id                  = "vpc-00000000000000000"
    private_route_table_ids = ["rtb-00000000000000000"]
  }
}

inputs = {
  vpc_id          = dependency.network.outputs.vpc_id
  route_table_ids = dependency.network.outputs.private_route_table_ids
}
