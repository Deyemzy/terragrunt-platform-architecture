# Root Terragrunt config. Every unit under live/ includes this file, so the
# backend, provider and tagging rules are defined once and inherited everywhere.

locals {
  # Walk up from the unit directory to pick up account, environment and region settings.
  account_cfg = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_cfg     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_cfg  = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  account_id  = local.account_cfg.locals.account_id
  environment = local.env_cfg.locals.environment
  aws_region  = local.region_cfg.locals.aws_region

  # Environment tags plus a few tags applied to every resource.
  common_tags = merge(
    local.env_cfg.locals.common_tags,
    {
      Environment = local.environment
      ManagedBy   = "Terragrunt"
      Repository  = "terragrunt-platform-architecture"
    }
  )
}

# One S3 state bucket per account. The state key mirrors the unit path, so each
# unit (network, security-group, ...) gets its own state file and blast radius.
remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket       = "deyemzy-platform-state-${local.account_id}"
    key          = "${path_relative_to_include()}/tofu.tfstate"
    region       = local.aws_region
    encrypt      = true
    use_lockfile = true # Native S3 locking, no DynamoDB table needed

    s3_bucket_tags = local.common_tags
  }
}

# Generate the AWS provider for every unit. allowed_account_ids makes a run
# fail if the current credentials point at the wrong AWS account.
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"

  # Only the provider block is generated. Version constraints live in each
  # module's versions.tf; a second required_providers block here would make
  # tofu init fail with "Duplicate required providers configuration".
  contents = <<EOF_PROVIDER
provider "aws" {
  region              = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]

  default_tags {
    tags = ${jsonencode(local.common_tags)}
  }
}
EOF_PROVIDER
}
