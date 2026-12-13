provider "aws" {
  region = "us-east-1"
}

# Primary S3 Bucket
resource "aws_s3_bucket" "primary_bucket" {
  bucket = "my-primary-bucket"
  acl    = "private"

  tags = {
    Name        = "PrimaryBucket"
    Environment = "Production"
  }
}

# Log S3 Bucket
resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket"
  acl    = "log-delivery-write"

  tags = {
    Name        = "LogBucket"
    Environment = "Production"
  }
}

# Logging Configuration for Primary Bucket
resource "aws_s3_bucket_logging" "primary_bucket_logging" {
  bucket        = aws_s3_bucket.primary_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "logs/"
}