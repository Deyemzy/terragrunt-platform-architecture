variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "route_table_ids" {
  type        = list(string)
  description = "Route tables to associate with the S3 gateway endpoint."
}
