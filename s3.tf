resource "aws_s3_bucket" "inbox" {
  # The inbox is a short-lived store for raw inbound mail, expired by the
  # lifecycle rule below. These checks do not fit that purpose:
  #checkov:skip=CKV_AWS_18:Access logging would need a second bucket for a transient mail store
  #checkov:skip=CKV_AWS_21:Versioning would keep expired messages and defeat message_retention_days
  #checkov:skip=CKV_AWS_144:Cross-region replication of a transient inbox is not wanted
  #checkov:skip=CKV_AWS_145:Default SSE-S3 is used; SES writing with a KMS key would require key policy changes for every consumer
  #checkov:skip=CKV2_AWS_62:No event notifications are needed; the Lambda is invoked by the SES receipt rule
  bucket = local.bucket_name
  tags   = module.this.tags
}

resource "aws_s3_bucket_public_access_block" "inbox" {
  bucket = aws_s3_bucket.inbox.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "inbox" {
  bucket = aws_s3_bucket.inbox.id

  rule {
    id     = "expire-messages"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }

    expiration {
      days = var.message_retention_days
    }
  }
}

resource "aws_s3_bucket_policy" "inbox" {
  bucket = aws_s3_bucket.inbox.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ses.amazonaws.com" }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.inbox.arn}/*"
      Condition = {
        StringEquals = {
          "AWS:SourceAccount" = local.account_id
        }
      }
    }]
  })
}
