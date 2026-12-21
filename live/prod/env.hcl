# Settings shared by every prod unit.
locals {
  environment        = "prod"
  vpc_cidr           = "10.20.0.0/16"
  enable_nat_gateway = false # NAT Gateway is billed hourly; turn on only when needed

  # VPC flow logs
  flow_log_retention_days = 90
  flow_log_force_destroy  = false # never delete a bucket that still holds logs

  # Tags merged into every resource by root.hcl.
  common_tags = {
    Owner      = "PlatformEngineering"
    CostCenter = "production"
    DataClass  = "internal"
  }
}
