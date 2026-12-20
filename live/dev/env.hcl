# Settings shared by every dev unit.
locals {
  environment        = "dev"
  vpc_cidr           = "10.10.0.0/16"
  enable_nat_gateway = false # NAT Gateway is billed hourly; turn on only when needed

  # Tags merged into every resource by root.hcl.
  common_tags = {
    Owner      = "PlatformEngineering"
    CostCenter = "learning"
    DataClass  = "non-sensitive"
  }
}
