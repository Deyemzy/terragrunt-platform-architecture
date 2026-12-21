output "flow_log_id" {
  description = "VPC flow log ID."
  value       = aws_flow_log.this.id
}

output "bucket_name" {
  description = "S3 bucket that receives the flow logs."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  description = "ARN of the flow log bucket."
  value       = aws_s3_bucket.this.arn
}
