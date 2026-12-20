# Look up the region so the service name works in any region.
data "aws_region" "current" {}

# Gateway endpoints are free and add an S3 route to the given route tables.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.route_table_ids

  tags = {
    Name = "s3-gateway-endpoint"
  }
}
