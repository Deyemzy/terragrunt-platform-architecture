# Region for every unit in this folder.
locals {
  aws_region = "us-east-1"

  # AZs used by the network unit. The network module expects exactly two.
  availability_zones = ["us-east-1a", "us-east-1b"]
}
