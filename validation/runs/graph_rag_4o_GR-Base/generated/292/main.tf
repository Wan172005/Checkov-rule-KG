provider "aws" {
  region = "us-east-1"
}

# General-purpose S3 bucket
resource "aws_s3_bucket" "main_bucket" {
  bucket = "my-main-bucket"

  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "main_bucket_acl" {
  bucket = aws_s3_bucket.main_bucket.id
  acl    = "private"
}

# Logging S3 bucket
resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket"

  tags = {
    Name        = "Log Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "log_bucket_acl" {
  bucket = aws_s3_bucket.log_bucket.id
  acl    = "log-delivery-write"
}

# Configure logging for the main bucket
resource "aws_s3_bucket_logging" "main_bucket_logging" {
  bucket        = aws_s3_bucket.main_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "log/"
}