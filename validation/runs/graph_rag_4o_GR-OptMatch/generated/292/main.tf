provider "aws" {
  region = "us-east-1"
}

# Main S3 bucket
resource "aws_s3_bucket" "main_bucket" {
  bucket = "main-bucket-example-12345"
  acl    = "private"

  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

# Log S3 bucket
resource "aws_s3_bucket" "log_bucket" {
  bucket = "log-bucket-example-12345"
  acl    = "log-delivery-write"

  tags = {
    Name        = "Log Bucket"
    Environment = "Production"
  }
}

# Logging configuration for the main bucket
resource "aws_s3_bucket_logging" "main_bucket_logging" {
  bucket        = aws_s3_bucket.main_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "log/"
}