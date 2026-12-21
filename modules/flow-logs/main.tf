# VPC flow logs delivered to a private, encrypted S3 bucket.
# S3 is the cheapest destination and needs no IAM role: the log delivery
# service writes through the bucket policy below.

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.region

  # Bucket names are global, so the account ID keeps this one unique.
  bucket_name = "${var.name}-flow-logs-${local.account_id}"
}

resource "aws_s3_bucket" "this" {
  bucket        = local.bucket_name
  force_destroy = var.force_destroy

  tags = {
    Name = local.bucket_name
  }
}

# No ACLs: the bucket owner owns every object, including delivered logs.
resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Logs pile up quickly; expire them so storage cost stays flat.
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    id     = "expire-flow-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = var.retention_days
    }
  }
}

# Only the AWS log delivery service, acting for this account, may write logs.
# The SourceAccount/SourceArn conditions stop other accounts from using it.
data "aws_iam_policy_document" "bucket" {
  statement {
    sid     = "AWSLogDeliveryWrite"
    actions = ["s3:PutObject"]

    # With hive_compatible_partitions = true, AWS writes under
    # AWSLogs/aws-account-id=<id>/ instead of AWSLogs/<id>/. Allow both, or
    # AWS patches the policy itself on create and the next plan reverts it.
    resources = [
      "${aws_s3_bucket.this.arn}/AWSLogs/${local.account_id}/*",
      "${aws_s3_bucket.this.arn}/AWSLogs/aws-account-id=${local.account_id}/*",
    ]

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:logs:${local.region}:${local.account_id}:*"]
    }
  }

  statement {
    sid       = "AWSLogDeliveryAclCheck"
    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.this.arn]

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:logs:${local.region}:${local.account_id}:*"]
    }
  }

  # Refuse any request that is not over HTTPS.
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.this.arn, "${aws_s3_bucket.this.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.bucket.json

  # The public access block must exist before a policy is attached.
  depends_on = [aws_s3_bucket_public_access_block.this]
}

resource "aws_flow_log" "this" {
  vpc_id               = var.vpc_id
  traffic_type         = var.traffic_type
  log_destination_type = "s3"
  log_destination      = aws_s3_bucket.this.arn

  # Hive-style hourly folders (year=/month=/day=/hour=) keep Athena queries cheap later.
  destination_options {
    file_format                = "plain-text"
    hive_compatible_partitions = true
    per_hour_partition         = true
  }

  tags = {
    Name = "${var.name}-flow-log"
  }

  # Delivery fails if the bucket policy is not in place yet.
  depends_on = [aws_s3_bucket_policy.this]
}
