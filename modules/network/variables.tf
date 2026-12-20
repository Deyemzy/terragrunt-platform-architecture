variable "name" {
  description = "Base name for network resources."
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Two availability zones used by the lab."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly two availability zones are required for this lab."
  }
}

variable "enable_nat_gateway" {
  description = "Create one NAT Gateway and private default routes. Disabled by default to control cost."
  type        = bool
  default     = false
}
