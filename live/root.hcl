locals {
  account_cfg = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_cfg     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_cfg  = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  account_id  = local.account_cfg.locals.account_id
  environment = local.env_cfg.locals.environment
  aws_region  = local.region_cfg.locals.aws_region

  common_tags = merge(
    local.env_cfg.locals.common_tags,
    {
      Environment = local.environment
      ManagedBy   = "Terragrunt"
      Repository  = "terragrunt-platform-architecture"
    }
  )
}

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
    use_lockfile = true

    s3_bucket_tags = local.common_tags
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<EOF_PROVIDER
terraform {
  required_version = ">= 1.13.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]

  default_tags {
    tags = ${jsonencode(local.common_tags)}
  }
}
EOF_PROVIDER
}
