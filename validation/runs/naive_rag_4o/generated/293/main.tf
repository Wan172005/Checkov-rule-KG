provider "aws" {
  region = "us-east-1"
}

# Main S3 bucket for storing data
resource "aws_s3_bucket" "main_bucket" {
  bucket = "my-main-bucket-12345"
  acl    = "private"

  tags = {
    Name        = "MainBucket"
    Environment = "Production"
  }
}

# S3 bucket for storing server access logs
resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket-12345"
  acl    = "log-delivery-write"

  tags = {
    Name        = "LogBucket"
    Environment = "Production"
  }
}

# Enable server access logging for the main bucket
resource "aws_s3_bucket_logging" "main_bucket_logging" {
  bucket        = aws_s3_bucket.main_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "logs/"
}