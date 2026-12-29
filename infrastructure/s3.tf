# s3.tf - S3 bucket for file storage

# Generate a random UUID for S3 bucket name
resource "random_uuid" "bucket_uuid" {}

# S3 Bucket for file storage
resource "aws_s3_bucket" "app_bucket" {
  bucket        = random_uuid.bucket_uuid.result
  force_destroy = true

  tags = {
    Name = "csye6225-${random_uuid.bucket_uuid.result}"
  }
}

# Make bucket private
resource "aws_s3_bucket_public_access_block" "app_bucket_access" {
  bucket = aws_s3_bucket.app_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable KMS encryption with custom key
resource "aws_s3_bucket_server_side_encryption_configuration" "bucket_encryption" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3_key.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

# Configure lifecycle policy
resource "aws_s3_bucket_lifecycle_configuration" "bucket_lifecycle" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    filter {
      prefix = ""
    }

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}