locals {
  environment        = "prod"
  vpc_cidr           = "10.20.0.0/16"
  enable_nat_gateway = false

  common_tags = {
    Owner       = "PlatformEngineering"
    CostCenter  = "production"
    DataClass   = "internal"
  }
}
