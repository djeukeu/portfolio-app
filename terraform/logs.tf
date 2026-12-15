resource "aws_s3_bucket" "s3_alb_logs" {
  # checkov:skip=CKV2_AWS_62:Event notifications are not part of the current ALB access log bucket design.
  # checkov:skip=CKV_AWS_18:Logging this log bucket to itself would create recursive logging; a separate destination bucket is not configured.
  # checkov:skip=CKV_AWS_144:Cross-region replication is not configured for this deployment's access logs.
  # checkov:skip=CKV_AWS_145:The bucket uses S3-managed encryption; a customer-managed KMS key is not configured.
  bucket        = "${var.app_name}-lb-logs-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

}

resource "aws_s3_bucket_public_access_block" "s3_alb_logs_access_block" {
  bucket                  = aws_s3_bucket.s3_alb_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_versioning" "s3_alb_logs_versioning" {
  bucket = aws_s3_bucket.s3_alb_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "s3_alb_logs_lifecycle" {
  bucket = aws_s3_bucket.s3_alb_logs.id

  rule {
    id     = "expire-old-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

}

resource "aws_cloudwatch_log_group" "ecs_log_group" {
  # checkov:skip=CKV_AWS_338:Only used for logging, only 30 days retention is needed
  # checkov:skip=CKV_AWS_158:KMS is not needed for logging; no sensitive data is stored in these logs.
  name              = "/ecs/${var.app_name}"
  retention_in_days = 30
}

resource "aws_cloudwatch_log_group" "ecs_container_insights" {
  # checkov:skip=CKV_AWS_338:Only used for logging, only 14 days retention is needed
  # checkov:skip=CKV_AWS_158:KMS is not needed for logging; no sensitive data is stored in these logs.
  name              = "/aws/ecs/containerinsights/${var.app_name}-cluster/performance"
  retention_in_days = 14
}
