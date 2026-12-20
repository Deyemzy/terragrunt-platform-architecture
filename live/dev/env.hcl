locals {
  environment        = "dev"
  vpc_cidr           = "10.10.0.0/16"
  enable_nat_gateway = false

  common_tags = {
    Owner       = "PlatformEngineering"
    CostCenter  = "learning"
    DataClass   = "non-sensitive"
  }
}
